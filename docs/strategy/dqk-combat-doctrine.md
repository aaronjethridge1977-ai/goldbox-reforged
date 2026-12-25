# DQK combat doctrine (the Fight lane; one page; read in full before every set fight, both lanes)

Drafted by Rematch 6 (2026-12-23) from `darkqueen-lessons.md` and `rematch/beholders.md` step 6. Detail and sources
live there and in `darkqueen-fight-plans.md` (its foe table); this page stays one page. The fight card wins over it.

## Controls (this engine, DOSBox; *seen*)
- **MOVE / ATTACK:** keypad steps (kp1-kp9); **Esc undoes the move**; **d is DONE** (menu back). At the menu **e is END**
  (it ends the turn where the member stands: never press it beside a foe you meant to leave).
- **AIM:** n/p walk the target list (only targets in range and sight; RANGE shown); **t** takes the target; AIM MANUAL for
  an empty square (area spells, a beholder not in the list). Aim before every area spell (card 8).
- **READY in combat** through VIEW ITEMS costs no turn (swap lance <-> bow freely). **Staff slings are two-handed**
  (shield and mace off: AC drops 2-3); the **Dart of Hornet's Nest readies alone** (not with plain darts).
- **A missile can't fire with a foe touching the shooter** (no TARGET at any range): step off first, or melee.
- **A delayed spell aims when it goes off, not when it begins:** CAST shows BEGINS CASTING and the turn passes;
  the SPELL: aim opens later, during another member's turn. **A spell's aim list can start with the caster or an ally
  as a TARGET:** read the name before t (Rematch 6: an MM killed MOONSHINE herself). Spell aims show no RANGE.
- **Never QUICK in a set fight** (random fights: card 19). Every turn by hand; read each enemy turn's text (the log is the evidence, card 15).
- Lab saves: `selm.sh NAME` selects at camp only; `dqpos.sh` SAVES OVER slot I.

## Pre-fight checklist (at the door; the Player arrives with 1-6 done)
1. Rested, every spell memorized per the plan row; HP full. Door saved in its own slot.
2. Each fighter's best weapon readied (+3 or better where the foe needs it); **a missile weapon on every member who can
   use one** (bows SIR/AXEL, slings BAND/BOO, darts LUNA/MOONSHINE), carried for a swap.
3. Wands and the Necklace on whoever acts early; identified items readied (bracers, cloaks, rings).
4. Coins dropped or pooled: 800 steel takes a cleric from move 9 to 3.
5. Training done if due (a town), scrolls read or carried by a caster who can use them.
6. Foes' records read (HP, AC, immunities, MR, specials); the deadliest named before round 1 (card 16).
7. Buffs last, counting steps: Prayer, Bless, PfE; Resist Fire/Minor Globe per foe. **A scripted transition (a fall,
   a teleport) may strip them:** check one buff on VIEW after it the first time.
8. Read the start before round 1 (card 9): who is beside what, who can see whom.

## Round habits
- Round 1: what goes off at once (MM, Stinking Cloud, wands, Necklace) when foes act before our delayed casts.
- **Holds on the deadliest first** (card 6); a held or HELPLESS foe dies to one blow or one missile: finish them.
- Mages cast from a square no foe reaches this round; a mage hit before her turn loses CAST: DELAY her only if she can
  step out of reach, else MM or a wand (instant).
- Fireball: dx²+dy² ≤ 10 from the aim indoors; find the empty aim square that misses ours (card 3).
- After the fight: VIEW each member's STATUS (0 HP hides DEAD, GONE, PETRIFIED).

## Foes (one line each; the full table is darkqueen-fight-plans.md §foes)
- **Beholders:** immune to spells; rays (FEAR every round, CAUSE SERIOUS, DEATH, FLESH TO STONE, DISINTEGRATE) reach
  ~9-10, as far as a bow: **range doesn't protect; only being out of its sight does.** Weapons only; fighters on it,
  everyone else out of its line. It closes to melee by round ~5. No Remove Fear in DQK: Dispel Magic is the only cure.
  **One loss** -> pass by edit (card 17, Jeremy 2026-12-23 13:56; L7, L9 were passed after two).
- **Gorgons:** petrifying breath; take spells: MM (23-34 a cast vs 36 HP), Hold Monsters; then missiles/blows on the held.
- **Purple worms:** swallow, poison sting; no magic defence: Hold Monsters, then gang.
- **Otyughs (greater):** many blows, disease; large (2x2): Fireball, Cone, Hold Monsters, gang.
- **Boring beetles:** weak (23 HP), many: Fireball knots, blows.
- **Umber hulks:** gaze holds; Hold Monster fails: Fireball, Cone, MM, melee.
- **Iron golems:** +3 weapons only; fire heals; Lightning slows. **Fire minions:** Cone (double); no Fireball.
- **Dark/Thenol wizards:** DBF at the first chance: spread; MM and arrows first (card 5); 5th+ spells pass a Globe.
- **Auraks:** explode after the 2nd death: step away. **Enchanted bozaks:** Fire Shield (cold); Cone or DBF.
  For every enchanted draconian, the next section wins over these lines.

## Enchanted draconians (Strategist 11, 2026-12-25; the code behind it: `darkqueen-fight-plans.md` §7.9)
**What the game does** (*code*, DQK.EXE). "Enchanted" is **magic resistance**: a spell fails when d100 <= MR + 5 x (11 -
caster level). At our levels 17-18 a spell fails on an enchanted kapak 1 time in 4, bozak 2 in 5, **sivak 1 in 2, aurak
3 in 5**, then the save. **Death Spell never works on them** (over 8 HD); **PWK never on a sivak or aurak** (max HP over
60), yes on a kapak or bozak. **Every weapon hurts them** (no +N bar). Plain draconians (MR 20-30) take spells in full:
Death Spell, PWK, Fireball, Hold Monsters. Death effects: **bozak** an Ice Storm, 2 squares round it; **sivak** a Meteor
Swarm, about 2 squares (no Globe stops it; Resist Fire halves it); **kapak** an acid pool. **Bozak's zap** is its Fire Shield:
twice the damage of each blow back on the striker, for the fight's first 10 rounds or until Dispel Magic (80% from
our clerics). **Aurak:** 1st death, it goes mad and **loses its spells** (no more DBF, Meteor, Disintegrate); 2nd death
(or 6 rounds mad), it rises in a new form nothing hurts; **3 rounds later it explodes: 16d8 (avg 72) on each of the 8
squares round it, its own side too**. From its first death it **zaps one member beside it, 8d8 (up to 64), each turn**:
only beside it, but it moves 15 and follows.
**Formation:** fight in the open, never a corner or a dead end (A41's corner killed BOO); the start bunches the party, so
before contact move to a loose line with a square between members. Fighters in front; clerics 2 back; mages 4+ from any
draconian, out of the auraks' sight.
**Round 1:** mages kill the casters: PWK on each dark wizard (37 HP, MR 0), PWK on a bozak or kapak once the wizards are
down, Cone of Cold on a bozak knot (its cold shield doubles it) where none of ours stands. Clerics: Dispel Magic on the
bozaks (range 6) before anyone strikes one. **All the fighters on the enchanted auraks:** a first death in round 1-2
ends their DBFs and Meteors.
**Round 2:** the second aurak's first death; then the sivaks one at a time (the killer at full HP, everyone else 3+
away); bozaks only once dispelled (or after round 10); kapaks last (or PWK).
**Step away:** (1) before the blow that kills a sivak or bozak: everyone but the killer 3+ squares off; (2) when an aurak
goes mad: leave beside it only a fighter over 64 HP; (3) **the round it rises: everyone off its 8 squares and keep off
for 3 rounds** (DELAY, then move; a walled-in member steps first). Kill a mad aurak a 2nd time only when that leaves
nobody pinned beside it; better beside its own side: the blast kills them.
**Spells worth casting:** on the party: Prayer, Bless, Protection from Evil, Resist Fire on all (bursts, DBF), Globes on
the mages (the plain auraks' bolts), Haste on the fighters where it's known; Heal for whoever the new form reaches. On
the foes: PWK (wizards, kapaks, bozaks), Dispel Magic (bozaks), Cone of Cold (bozaks); anything on the plain draconians.
**Leave alone:** Death Spell, Hold Monsters, PWS and MM on enchanted ones (1 in 2 to 1 in 4 lands, and a held aurak still
has 3 lives); Flame Strike or blows on a new form; melee on a bozak with its shield up; a hurt member beside a dying one.

**The fights ahead** (the ECL's loads, `glbecl.py dis --pools`; foes: E = enchanted; PR = `dqrace.py pr` with the
Player's party (save H, 2026-12-24 23:22) as the tool counts it / weapons only (`--no-spells`): the tool lets our spells
through in full, so the truth is between. **Lost twice each: A2 2.1 / 0.5, A41 0.8 / 0.2, A39 0.6 / 0.1.** Whether
each Aldinanachru row is still ahead: the Player's log has only A2, A38, A39 and A41 as set fights.)
| ECL | Fight (the text) | Foes | PR | Plan |
|---|---|---|---|---|
| 37:92CE, 37:950A (A13) | "they leap across the room"; the auraks preparing spells | aurak x3, E aurak x1 | 3.7 / 1.5 | A13: Dispel Magic before entering (*book*). Death Spell and PWK on the plain three (MR 30: they land); all four fighters on the E aurak |
| 38:9DEA (A14) | "the dogs laugh and shimmer" | aurak x6, E aurak x1 | 2.2 / 0.8 | Death Spell on the six (8 HD each costs 20 of 8-160) and Fireball the rest; fighters on the E aurak |
| 37:9607 (A9) | "draconians charge down the hall" | E sivak x2, aurak x3, E aurak x1 | 2.4 / 0.8 | as A13; the sivaks reach us first: fighters kill them one at a time, the rest 3+ back |
| 37:A59A (A7) | ATTACK / LEAVE | E sivak x2, aurak x4, E aurak x1 | 2.1 / 0.6 | **LEAVE** (optional, under the line); if taken, as A9 |
| 37:8E35 | the gnome ship ("transform into draconians") | E kapak, bozak, sivak, aurak x1 each | 3.6 / 1.2 | fighters on the aurak; PWK the kapak, Dispel then PWK the bozak; sivak last, its killer alone |
| 38:8CBC (A26) | the minotaurs' meeting | E kapak x2, E bozak x2, E sivak x3 | 3.7 / 1.0 | no aurak: PWK the kapaks and the dispelled bozaks from range; fighters on the sivaks one at a time |
| 37:90BE | ("MISSED!") | E bozak x2, E sivak x2, E aurak x2 | 1.5 / 0.3 | two fighters on each aurak in round 1; clerics Dispel both bozaks; then as the gnome ship |
| 44:9C96 | "they must not disturb the Iron Flower" | E sivak x4, E baaz x3, E kapak x2, E bozak x2 | 2.7 / 0.6 | no aurak: PWK kapaks and bozaks; sivaks one at a time; spare weapons (baaz) |
| 44:905E | "dejected draconians huddle here" | sivak x4, bozak x2, aurak x1 + E sivak x2, E bozak x2, E aurak x2 | 1.0 / 0.3 | round 1 Fireball / DBF the plain knot (they take it); fighters on the E auraks |
| 44:9F34 | "a band of draconians locked in this cell" | E sivak x2, E bozak x2, E aurak x2, E kapak x2 | 1.3 / 0.3 | as 37:90BE; a cell door: fight from the corridor's mouth, not inside |
| 44:A2DC | "the aurak drops the mirror" | E aurak x1, E sivak x2, E kapak x5, E bozak x5 | 1.1 / 0.2 | fighters on the aurak; mages PWK kapaks and bozaks (10 of them: the mages' whole round 1-3); Dispel the bozaks first |
| 44:84CD | "discovered by minions of the Dark Queen" | E sivak x3, E aurak x2, dark wizard, black rogue x4, E bozak x2, greater disir | 0.5 / 0.1 | the wizard by PWK; the rogues by Fireball; then as 37:90BE |
| 44:9E78 | "scampering feet behind you" (gnome allies) | E kapak x4, E aurak x2, green x4, red x3, black x2 dragons | 0.6 / 0.1 | the dragons are the fight (§7.8's plan: spread, Hold, lances); the auraks' first deaths by two fighters |
| 44:9A61 | "she hisses to you" | beholder x4, aurak x2, death dragon x2, E aurak x1, E sivak x3 | 0.3 / 0.0 | the beholders decide it (out of their sight; one loss -> card 17) |
| 43:82AE, 8315, 8393 | the Temple's waves ("lay out my red carpet", "a second wave", "too many servants") | each 1-2 E auraks among dragons, liches, fireshadows, beholders, wizards | 0.7 / 0.2, 0.1 / 0.0, 0.2 / 0.0 | rest before; the casters and dragons first (the Tombs' plans); the auraks' first deaths by blows |
| 43:91D1, 9363 | the Iron Flower's battle (gnome allies) | dragons x7-8, E bozak x3 + E sivak x3, or E traag x4 + E aurak x2 | 0.4 / 0.1, 0.7 / 0.2 | dragons first; the tool doesn't count the gnome allies |
| 45:8AD5 | Thenol band ("they fan out") | 28 Thenol + E aurak x1 | 0.5 / 0.1 | Fireball the Thenol knots; fighters on the aurak |
| 45:945D | "something in the room inhibits magic" | E sivak x3, E bozak x5, amphi dragon x2, eye of the deep x2, death dragon, fire minion x2 | 0.5 / 0.1 | no spells either side: weapons only is the true figure; bozaks after round 10 (no Dispel) |
- **Undead drainers:** a drain = a reload; Prayer + Bless + PfE first; MM, Flame Strike on casters.
- **Dragons:** breath = its HP: spread, Hold Monsters, the lance; Resist Fire on red.
