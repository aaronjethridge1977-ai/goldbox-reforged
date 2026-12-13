# The Player's fight doctrine

How to fight, in layers (Jeremy 2026-12-01 20:44 through the Lead: generic combat first, then enemy types, then each
game and each set battle). The decision core (`tools/original_player/doctrine.py`) reads layers 0-2 every round and
cites a rule id for each choice (the field file and the turn report print it); a set battle's supplement is read at its
door. Every line keeps its source: *Jeremy*, *seen* (the original, a named run), *code* (the game's code), *book*
(manual, cluebook), *players*. Where two rules clash the earlier one wins. First cut by Player 85 (2026-12-01); layer 2
redrafted from sources by Player 86 (2026-12-02) for Jeremy to correct. **Generic rules only** (Jeremy's review,
2026-12-06 through the Lead 08:28; restructured by Player 135): a game's spells, foes, budgets and set battles live in
`docs/strategy/<game>.md` (section 3 the set battles, section 4 the spells and the foes under these ids); a line here
that only one game needs moves there, its id kept as a pointer so the core's citations still resolve.

## Layer 0: party combat, any game (as far as it carries)

- **P1 Disable before damage:** a foe asleep, held or nauseated deals nothing and dies to one blow; damage spells come
  after the dangerous are out of the fight. *Jeremy* (playbook 5 "Attacking", his play 2026-11-22)
- **P2 Focus:** put the blows on one dangerous foe at a time; finish the helpless before they wake. *book* + *Jeremy*
- **P3 Protect the casters:** a line in front, the casters behind it and out of reach; nobody alone. *Jeremy*
- **P4 Every member's turn counts:** nobody idle while a foe that deserves his spell or blow stands. *Jeremy*
- **P5 Spend in proportion to the threat:** weapons on the weak, spells on the dangerous, consumables on what spells
  can't cover; a won fight that cost the next fight's spells is a loss deferred. *Jeremy* (2026-12-01 19:34, 20:01)
  **Where a rest follows, P9 replaces this** (Jeremy, 2026-12-13): P5's thrift is for stretches with no rest before the
  next hard fight.
- **P6 Reload is a tactic:** save at a hard fight's door with spells whole; reload the moment a try is clearly lost (a
  death, a drain, the opening failed). *Jeremy* (playbook "Reload is a tactic"; poolrad Inbox 2026-12-01 19:28)
  A reloaded death is a loss, not a stop; stop for review after five losses at one fight, or at a death that would
  stand. *Jeremy* (Decisions 2026-12-03 11:55)
  **Fail fast** (*Jeremy*, 2026-12-13, through the Lead): **stop a try at the first death**; a set fight allows **up to 5
  round-1 restarts, each with a new seed** (the same seed replays the same round 1 in DOSBox), counted apart from tries.
  Restart when round 1 misses the plan's opening condition (the strategy's, section S). Why: Jeremy drops a bad
  opening in seconds; at Dracandros the Player played 61% of its losing dice after a member was down
  (`human-pace-curse.md`).
- **P7 Haste ages (Pool; moved):** where Haste ages its targets, Haste only where the game's file says. The rule and
  each game's line: poolrad.md section 4 ("Rules moved from the doctrine"); Curse's Haste ages nobody (curse.md section 4).
  **Haste only when absolutely necessary** (*Jeremy*, 2026-12-13): in Pools of Darkness it ages every target a year
  (*seen* in camp, Player 163; in a fight: open).
- **P8 No timer wins (Jeremy, 2026-12-04 13:10):** a fight ended by the original's 15 rounds without a blow (Curse cbtacts MakeAttack / combat.pas EndOfRound) is never a tactic and never counts as a win, even if the game scores it won (Player 120: Tyranthraxus untouched, the ending ran).

## Layer 1: combat in Gold Box AD&D (1st edition as the engine plays it)

- **M1 The round:** every figure acts once a round in an order the game draws; a hasted figure gets double attacks and
  moves (not two spells). A spell marked "next turn" (Hold Person, Fireball, Haste, Bless, Prayer, Cure Light Wounds in
  Pool) goes off later and **is lost if the caster is hit first**; a caster hit before his turn has no CAST that round.
  *code* (START.EXE spell table; GAME.OVR) + *seen* (Player 83, the outpost) -> cast delayed spells from out of reach.
- **M2 Reach and free attacks:** melee reaches the 8 squares around a figure; stepping away from (or past) an adjacent
  awake foe gives it a free blow at your back while its blow this round is still to come. A missile can't be fired with a
  foe adjacent. *book* (Manual) + *code* (GAME.OVR 0x132F8) -> plan positions before contact; don't walk the wounded out.
- **M3 Hitting:** a d20 roll hits when it reaches THAC0 minus the target's AC; a +1 weapon is +1 to hit and damage. The
  third and later attackers on one foe strike its rear at a worse AC. *book* -> gang up three on a dangerous foe.
- **M4 The fighter's sweep:** against foes under 1 HD (kobolds, goblins...) a fighter gets one attack per level, each
  kill moving on to the next adjacent foe. *code* + *Jeremy* (2026-12-01 10:58, 19:34) -> place fighters where the most
  weak foes touch them; weak masses take no spells.
- **M5 Saving throws:** most area spells allow a save (Fireball half damage, Stinking Cloud none taken on a save, Hold
  Person none); Prayer lowers the enemy's saves by 1. Sleep has no save but a hit-dice pool. *book* + *code*
- **M6 Area spells: no ally inside, ever.** Each spell's shape, size, range and targets are the game's (a spells
  section in each game's file, section 4: Pool's measured shapes in poolrad.md; Magic Missile one target in all four
  Forgotten Realms games). Aim so the shape takes the most foes and none of ours; where a shape isn't known, measure it
  in the spell lab first. *code* + *seen*
- **M7 Helpless foes:** asleep (5 rounds a caster level), held (cleric 4 + 1 a level), nauseated (d4+1 rounds): any one
  blow kills; they wake on time. *code* (GAME.OVR 0xF6C0)
- **M8 Disablers by kind:** Hold Person only on persons (one-square humans, humanoids: not undead, trolls, beasts);
  Sleep and Hold never on undead; Stinking Cloud on anything that breathes. *Jeremy* + *seen* (his 4:2 wights)
- **M9 Morale and fleeing:** foes break and run; fleeing foes needn't be chased unless they're the fight's goal; turned
  undead flee and don't fight back. *seen* (p37g1, p57i5) + *Jeremy* (2026-11-26 16:25)
  **Stuck foes** (held in place by the map, a web, a wall or their own script, or that won't come out): kill them from
  range when they're dangerous to stand beside (Magic Missile, missiles, area spells clear of us); go in and finish them
  in melee when they're not, or when range can't reach them. *Jeremy* (review 2026-12-06, through the Lead 08:28)
- **M10 Turning undead:** a cleric's TURN in round 1, against dangerous undead only (drainers, paralysers). *Jeremy*
- **M11 Rest and memorize:** spells come back only by resting; a camp can be interrupted; memorize for the next fight,
  not the walk. *Jeremy* (2026-12-01 18:40)
- **M12 The line and the back rank:** four in front protect the back; fighters guard only when nothing is in reach;
  movement 6 from heavy armour is normal, load below what the armour gives is not. *Jeremy* (playbook 5; 2026-12-01 20:44)

## Layer 2: enemy types, the generic patterns (redrafted by Player 86, 2026-12-02; generic since Player 135, 2026-12-06)

The patterns for each type of foe, in any Gold Box game. **Each game's foes, places and numbers live in its file**
(section 4, "foes by the doctrine's enemy types"; Pool's moved from here on 2026-12-06; Krynn has its own foes and
gets its own lines). Sources as layer 0; *book* and *players* lines came from Pool's sources (ai-business-ideas
`research/pool-of-radiance-strategy.md` section 7) and hold as patterns. Ids E1-E12 keep their meaning (the core cites
them).

- **E1 Weak masses** (under 1 HD).
  - Weapons, fighters placed where most of them touch him (the sweep: a blow a level). *code* + *Jeremy* (2026-12-01)
  - The leaders are the mass's danger: Sleep or Hold Person on them, not on the rank and file; Sleep when the mass
    would reach the casters before the fighters thin it (Sleep has no save; short range; it can catch our own front).
    *Jeremy* + *book*
  - A short line with its flanks on walls, a doorway or corridor when outnumbered (about four can reach us there).
    *book* + *players* (the CRPG Addict)
  - Hold Person on the front rank blocks the ranks behind it; leaders with bows: go to them rather than wait. *book*
  - Foes that pick up weapons: don't leave weapons lying where they stand. *seen*
- **E2 Regenerators.**
  - Disable those touching us first (Stinking Cloud); kill them fast and together, the one in contact first. *Jeremy*
  - Hold their companions at the front with the best-AC fighters; everyone else, a square back, puts missiles and
    spells on the regenerators; bring them down at about the same time. *book*
  - A fallen regenerator that can rise: a figure stands on its square while the fight lasts; finish a helpless one only
    where someone can then hold its square; under our cloud: stand beside it, step on when the cloud lifts. Fire or
    acid may keep it down (each game's file). *Jeremy* (2026-11-30 12:22, 2026-12-01 20:11) + *seen* (p84m1 f02_r04)
- **E3 Drainers and paralysers.**
  - TURN in round 1, then area spells on the turned ones as they flee. *Jeremy* A veteran's refinement: TURN late in
    the round, once the fighters touch them, so they strike as the undead run. *players* (the CRPG Addict; untried here)
  - Drainers before casters: a drained level comes back by Restoration but not its XP. *players* (the CRPG Addict)
  - Sleep and Hold Person never on undead. *Jeremy* + *seen*
  - Undead that only silver or magic hurts: magic weapons in the fighters' hands, Magic Missile from the casters.
    *code* + *book*
  - Paralysers: kill them first or walk around them (a step past one draws its free blow); Protection from Evil and
    Prayer for the saves. *book* + *seen* + *code*
  - Fight drainers just after training (a restored level only brings XP to the level's floor); reload on any drain.
    *book* + *Jeremy*
  - Weak undead are fought, not turned (turned ones run and must be run down). *Jeremy* (2026-11-26)
  - Undead that raise their kind again: kill every one of a kind and its raiser. *book*
- **E4 Enemy casters and hordes.**
  - A hit before its turn loses its spell; Magic Missile never misses: Missile them every round they cast. *book*
    **Magic Missile is one target** in all four Forgotten Realms Gold Box games (Pool, Curse, Silver Blades, Pools of
    Darkness: the whole roll on one figure; Combat 117 read the spell tables and the handler, ours matches; Lead
    2026-12-06 09:07); Krynn and Buck Rogers are unchecked. *code*
  - An enemy caster with Hold Person (or any disabler) is the first target of our disablers, before any crowd; others
    come after the foes in contact. *Jeremy* (corrected 2026-11-22; 2026-11-27)
  - **Bunch or spread by what the foe has** (*Jeremy*, review 2026-12-06): against a horde of melee foes, bunch up (a
    tight line, flanks on walls) so fewer reach each member and each of ours has a friend beside him; against area
    spells and breath, spread so one blast takes one or two. Either way **nobody alone**: a lone member is the easy
    target (a horde surrounds him; a caster's Hold Person takes him round a corner). Fireball a group of their casters.
    *Jeremy* + *book* + *players* (the CRPG Addict). Left out on purpose: stepping beside a caster and back to draw its
    free blow (Jeremy's no-exploits list, research section "Jeremy's direction").
- **E5 Big single brutes.**
  - Sleep where their level allows (4 HD and under); else three on one (the third strikes its rear). *code* (M6) +
    *seen* (Combat Chat 34)
  - Fireball a pack of them. *Jeremy* (2026-12-01 20:11)
  - A foe that fights on below 0 HP for some rounds is killed before its timer ends: everyone in reach strikes it, a
    fighter with only weak foes beside him walks to it, Magic Missile if none reaches. *code* + *seen*
- **E6 Breathers and area attackers:** spread the party so one blast takes one or two; the casters not beside each
  other. *book*
- **E7 Poisoners and petrifiers.**
  - Disable before contact (Stinking Cloud in round 1); never trade blows; the poisoners before the others (poison
    kills unless a temple or Slow Poison is near). *Jeremy* + *players* (the CRPG Addict)
  - A readied mirror reflects the gaze; spells that raise saves first (Prayer, Protection from Evil). *code* + *book*
  - Slow Poison or Neutralize in hand before a known poisoners' fight. *book*
- **E8 Ranged and siege.**
  - When only they shoot, close at once (a missile can't be fired with a foe adjacent); when only we shoot, start at
    range and let them come. *book*
  - Sleep and Hold Person on the archers and the front rank behind which they stand; archers may run out of arrows.
    *book*
  - A volley before contact: cure the party up before it and spread out. *seen*
- **E9 Waves (Pool; moved):** poolrad.md section 4 ("Rules moved from the doctrine"); the pattern: cure between waves,
  keep the next wave's spells (P5).
- **E10 Special movers:** foes hit only as they move: GUARD (or DELAY) and strike as they come; poison: as E7. *book*
- **E11 The worst random band of an area:** avoid it (X4) or fight it disabled (each game's file names it: Pool's
  thri-kreen). *book*
- **E12 Talk first** (intelligent bands, patrols): PARLAY, then ABUSIVE scares off the nasty ones, NICE passes the
  neutral; some bands have words or answers that avoid the fight (each game's file). *book*
- **P9 Spend the spells when a rest is coming** (*Jeremy*, 2026-12-13 13:39, through the Lead): when a rest is possible
  before the next hard fight, **every caster empties his attack spells on the enemy from round 1**: no casters on
  GUARD, no melee grinds while a spell is left. Hoard only where no rest is possible (Pools' areas that refuse REST,
  a wave fight's later waves). This replaces P5's thrift and X4's "trash fights take no spells" wherever a rest follows.
- **P10 The danger check, every round before anything else** (*Jeremy*, 2026-12-13 15:51, through the Lead): any
  member who could die to the foes in reach this round is healed first (a cleric at risk heals himself first) or steps
  back out of reach; **a cleric never ends a turn on GUARD at low HP.** The clerics keep members from dying whenever
  possible. (The breach's restart 4, wall and burn, was nearly won and lost in round 3: ALWYN at 8 HP and TOMAS at 26
  guarded in reach of 123-HP, THAC0-4 warriors.)

## R. Reading the fight: the method before every hard fight

*Jeremy* (2026-12-13 16:33, through the Lead), from his win at Pools' Vaasan breach on his second try, where the
Player lost six tries over two hours fighting where it stood: **"Up to now, we've been brute forcing it."** The
Player planned spells; Jeremy planned **positions first, then spells**. This is his way of reading a fight, written as
a procedure: run it at the door of every hard fight (from the arena map and the foe sheet) and again at round 1
before anyone moves (from the real placement), and write the answer into the plan. It needs the battlefield map (walls,
open squares, line of sight) that the Coach is building; until it exists, read the walls from the arena's map.

**Order: the board, the fronts, the ground, the sight lines, the moves, the field, the targets, the end. Each step's
answer goes in the plan.**

- **R1 The whole board first.** Before the first move: every figure on both sides, grouped (melee, casters, missile
  users, and where each group stands); the walls, gaps, doors and corridors; who acts first. Nothing is decided from
  the figure next to the active member. *Jeremy*
- **R2 Count the fronts.** A front is a direction from which a group of foes can reach us within two rounds. **One
  front is the goal; never fight a war on two fronts.** Surrounded, or two groups closing from two sides: R3 is not
  optional. *Jeremy*
- **R3 Choose the ground.** Look for the place within our moves where walls cover the back and flanks and **an opening
  no wider than our front line** (one square a fighter) is the only way to us: a gap in a wall, a corridor, a corner.
  Weigh each candidate by: fronts left (one), the opening's width against our fighters, which enemy casters can still
  see it (R4), the moves to reach it and what it costs on the way. **Paying to get there is right:** a member knocked
  out falling back is cheaper than a fight on two fronts (Jeremy's cleric at the breach). No such ground: make one
  front with the field (R6) and kill or disable the other side first. *Jeremy*
- **R4 Sight lines.** A caster or archer who can't see us doesn't act. Prefer ground that hides us from part of the
  enemy (at the breach the southern casters never moved or cast: half the enemy out of the fight by where we stood),
  and check that our own casters can see their targets from it. *Jeremy* + *seen* (his breach)
- **R5 The moves, in turn order.** Each member falls back to his place as his turn comes: fighters to the opening,
  clerics behind them, **the magic-user anchored where walls and his AC protect him, with a way to fall back.** Whoever
  acts before reaching the ground casts only what doesn't cost the move (or moves first). *Jeremy*
- **R6 Shape the field.** Close every approach but one with walls we make (Blade Barrier: the computer won't step in;
  clouds), and **leave a deliberate funnel one or two squares wide into our fighters**; the fighters hold its mouth.
  The barriers also shred whoever is caught in them. *Jeremy*
- **R7 Targets: the enemy casters first, with area spells**, the group that can see us before the group that can't;
  then whatever comes through the funnel. *Jeremy* (P1, S1)
- **R8 Keep everyone alive and end it.** Every round, before anything else, the danger check (P10). Enemies surrender
  or flee after enough losses: **you needn't kill them all**; don't chase out of the ground. *Jeremy*
- **R9 The round-1 condition, and the restart.** Restart (P6) when round 1 ends with us still on two fronts, off the
  chosen ground, or with the opening's key spell lost; not after the losses come.

**What the plan says** (written before round 1, checked again at round 1): the board (R1) in a few lines; the fronts
and the ground chosen, with why (R2-R4); each member's move and first action in turn order (R5); the barriers and the
funnel (R6); the first targets (R7); the strategy from section S that the spells follow; the round-1 condition (R9).
**A plan that names spells but no ground is not a plan.**

**Worked example: Jeremy at the Vaasan breach** (Pools, try 2, nobody dead; the foe sheet in pools-of-darkness.md
section 3). R1: surrounded, warriors NW and SE with mages behind each. R2: two fronts, unacceptable. R3: a 4-square gap
in the wall behind us, the width of our front: fall back to it, each member on his turn (a cleric knocked out on the
way). R5: the magic-user at the wall's north corner, fallback open; Delayed Blast on the north group. R6: the other
cleric back; Blade Barrier north of the magic-user; the fighters back; a second Delayed Blast north (their casters dead);
a second Blade Barrier east of the magic-user shredded the warriors on him; the barriers left a 2-square funnel, and
the enemy ran through it into our fighters. R4: the southern casters couldn't see us and never acted. R8: heal the
wounded; enough killed, the rest surrendered, casters too.

## S. Strategies: pick one from the foe sheet

A set fight's plan names **one strategy, chosen from the foe sheet** (the monster records: numbers and kinds, their
spells, magic resistance, immunities, saves, what they see), says which sheet lines chose it, and states **the
round-1 condition** that, missed, means a restart (P6). Strategies are selected, never a default (*Jeremy*,
2026-12-13 15:38). **S1 is decided. S2-S7 and the order of choice are on trial** (*Jeremy*, 2026-12-13 15:49: "worth trying"; **the
takeaway: the Player needs a number of strategies to use**, so the set grows: a new one is added when a fight shows
a pattern none of these fits, with its fit, its steps and its round-1 condition). Each won or lost set fight's
report names the strategy used, so the trial shows which earn their place.

- **S1 Wall and burn** (*Jeremy*, 2026-12-13): **fits** many melee foes plus enemy casters, little magic resistance.
  (1) Resist on the whole party (Resist Fire against fire-casters). (2) Blade Barrier walls keep their melee from
  swarming us (the computer won't step into one). (3) The magic-user destroys them from range with area spells
  (Delayed Blast Fireball, Fireballs, Cones), ours caught under the resist if need be. (4) Enemy casters first.
  (5) Clerics heal (P10); fighters hold the front. **The ground first** (section R): the walls and the funnel need a
  place with one front. **Round-1 condition:** the walls up where their melee must come through,
  and the first area spell begun.
- **S2 Silence the choir** (trial): **fits** enemy casters standing together (three or more within 1 square of one
  foe), few melee. Silence on the foe beside them likeliest to fail his save (Otto's Dance first where known: a dancer
  rolls 1), then blows and missiles on the silenced. Sources: the primers' rule 3 (*code*, lookups.md 2026-12-12).
  **Round-1 condition:** Silence landed (the carrier failed).
- **S3 Hold and cut** (trial): **fits** a few strong humanoids or monsters with no hold immunity and low magic
  resistance (Pools' Vaasan warriors). Hold Person (humanoids) or Hold Monster first, then the fighters kill the
  held (a held figure dies to one blow: P1). **Round-1 condition:** most of the dangerous held.
- **S4 Steel** (trial): **fits** high magic resistance or spell immunity (drow, Pets of Kalistes 85%, Bane minions
  against death and charm; Gothmenes' no-magic fight). Buff in camp and at the door (Bless, Prayer, Resist),
  fighters and missiles carry the fight; spells only at foes without the resistance. **Round-1 condition:** the line formed, buffs up.
- **S5 Head first** (trial): **fits** one foe whose fall decides the fight (a boss, a gaze, the source of most of
  the damage: the medusa beside Dexam, Dracandros behind his globe). Every round-1 action that can reach him goes at
  him; the rest by the strategy that fits the guard. **Round-1 condition:** he is down, held or disabled; if not,
  restart (Jeremy restarted Dracandros four times in round 1).
- **S6 Hold the door** (trial): **fits** undead hordes, waves, save-or-die gazes or breath. Fight at a choke where
  few reach us, the best savers in front (playbook Inbox, Player 97), mirrors against gazes, clerics TURN; area spells
  into the choke. **Round-1 condition:** the line at the choke, nobody outside it.
- **S7 No fight** (trial): **fits** any fight the script lets the party avoid: a parley or bluff (Charisma 18 bluffs
  the party into Pools' Steading), a reply, a WAIT, invisibility past it. Read the script's menus (playbook Inbox,
  Player 72) before planning a fight. **Condition:** the script's answer.

**Section R comes first**: the ground and the moves, then the strategy for the spells.

**Choosing (trial): read the foe sheet in this order, first match wins, a second strategy for what's left.**
1. Can the script avoid it at no cost to the route? **S7.**
2. Does one foe decide the fight? **S5** against him, then 3-6 for the rest.
3. Magic resistance about 50% or more, or immunity to the spells planned? **S4** (spells only at the rest).
4. Many melee foes plus casters, little resistance? **S1.**
5. Casters bunched, few melee? **S2.**
6. A few strong figures that can be held? **S3.**
7. Undead, waves, gazes or breath? **S6.**

## Expedition (before and between fights)

- **X1 Memorize for the trip's hard fight**, rest outside it (town, a known safe square, the wilderness). *Jeremy*
- **X2 Cure before a known hard fight**, not every scratch on the walk; a member down ends the trip unless a cure in
  hand brings him over half at once. *Jeremy* (post rules; 2026-12-01)
- **X3 The pre-fight check at the door** (`precheck`): armed, best weapon readied, picks memorized, SEARCH off outside a
  marked area, no load below the armour's movement. *Jeremy* (Methods 8 audit; 2026-12-01 20:31, 20:44)
- **X4 Avoid what isn't worth it:** bands spotted or surprised: WAIT; face to face: FLEE; bloodthirsty: fight; trash
  fights take no spells. *Jeremy*
  **An unavoidable fight: start it at once** (FIGHT at the first menu): the party starts at range, and every turn
  spent on the menu (or an approach in the script) brings the foes a step closer. *Jeremy* (his experience, review
  2026-12-06) + *code* (Talonius' Pool v1.3, read only: the arena places the foes at the encounter's current distance,
  0-2, each approach takes one off); **to check in the original** (DOSBox: the same encounter fought at once and after
  WAIT; Player 135 has it open).
- **X6 Review every caster's whole spell list before every set fight** (*Jeremy*, 2026-12-13, through the Lead):
  each caster's **known spells**, not the last fight's loadout, against the foe sheet; memorize for the strategy
  chosen (section S). Blade Barrier sat unused all day in Pools because nobody did.
- **X5 Consumables per trip:** each stretch carries the Lead's budget; the endgame's consumables are kept for it. The
  budgets live in each game's file and the stretch's plan (Pool's party A: poolrad.md section 4; Silver Blades:
  `silver-blades-plan.md`). *Jeremy* (Gold Box Guide 13) + the Lead (2026-12-01 20:01)

## Layer 3: set battles (pointers; the plans live in each game's file)

A set battle gets a section in `docs/strategy/<game>.md` written as a **plan, not a key script**: the goal of each
round or wave, and what to do if it fails (a cloud missed, a caster hit first). Read it at the battle's door.

- **Pool:** poolrad.md section 3, "Set-battle plans": the kobold throne room (8:13), the finale's 12 guards and
  Tyranthraxus (5:7); the other hard fights by area in the same section.
- **Curse:** curse.md section 3 (Tilverton and the sewers, Hap, the Wizard's Tower, Yulash and the Pit, Zhentil Keep
  and the Beholder, Myth Drannor).
- **Silver Blades:** silver-blades.md section 3; `silver-blades-plan.md` (each stretch's set fights, the Black Circle
  HQ's practice room).
- **Pools of Darkness:** pools-of-darkness.md section 3.
- **Stuck fights in any game:** `stuck-fights.md`.
