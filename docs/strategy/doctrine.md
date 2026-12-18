# The Player's fight doctrine

**Read `docs/strategy/fight-card.md` first** (Jeremy's fight rules on one page; it wins over anything here).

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
- **P9 Every spell a set fight needs is available at its start** (*Jeremy*, 2026-12-15 17:28, restating 2026-12-13
  13:39): the test is the set fight, not the fight in front of us. **Spend freely before it** (a random band right
  before a set fight may take every spell) **provided they can be memorized again before the set fight.** So: every
  caster empties his attack spells from round 1 when a rest and memorizing fit between this fight and the next set
  fight; no casters on GUARD, no melee grinds while a spell is left. Hoard only what the next set fight needs and
  can't be got back (no rest possible: Pools' areas that refuse REST, a wave fight's later waves). This replaces P5's
  thrift and X4's "trash fights take no spells".
- **P10 The danger check, every round before anything else** (*Jeremy*, 2026-12-13 15:51, through the Lead): any
  member who could die to the foes in reach this round is healed first (a cleric at risk heals himself first) or steps
  back out of reach; **a cleric never ends a turn on GUARD at low HP.** The clerics keep members from dying whenever
  possible. (The breach's restart 4, wall and burn, was nearly won and lost in round 3: ALWYN at 8 HP and TOMAS at 26
  guarded in reach of 123-HP, THAC0-4 warriors.)

## R. Reading the fight (moved to `thinking.md`, 2026-12-13)

Jeremy's way of reading a fight is now **`docs/core/principles.md`, Part II, the commander's estimate**: read it before every
planned fight and when stuck. These ids stay so the core's citations resolve; each points to its question there ("thinking.md" below means that file).

- **R1 The whole board first:** thinking.md questions 2-3. *Jeremy*
- **R2 Count the fronts; never fight a war on two fronts:** question 3. *Jeremy*
- **R3 Choose the ground** (walls at back and flanks, an opening as wide as the front line; paying to get there is
  right): question 3. *Jeremy*
- **R4 Sight lines** (casters that can't see us don't act): question 3. *Jeremy*
- **R5 The moves, in turn order** (the magic-user anchored with a way back): question 6. *Jeremy*
- **R6 Shape the field** (barriers close all but a 1-2 square funnel into the fighters): questions 3 and 6. *Jeremy*
- **R7 Enemy casters first, with area spells:** question 6. *Jeremy*
- **R8 Keep everyone alive and end it** (P10; enemies surrender: don't chase): question 6. *Jeremy*
- **R9 The round-1 condition and the restart:** question 6; P6. *Jeremy*

**The strategies' home is now `docs/core/principles.md` Part IV** (named, explained, grown over time; the means in
`docs/core/gold-box.md`). S1-S7 below stay so the core's citations resolve: S1 wall and burn, S2 silence the casters,
S3 hold and cut, S4 steel, S5 head first, S6 hold the door, S7 no fight, S8 fall back out of sight; Part IV adds the fighting withdrawal, the
funnel, the killing ground, defeat in detail, first strike unseen and speed at a cost.

## S. Strategies: pick one from the foe sheet

A set fight's plan names **the strategy its chosen option uses** (`thinking.md` question 5) (the monster records: numbers and kinds, their
spells, magic resistance, immunities, saves, what they see), says which sheet lines chose it, and states **the
round-1 condition** that, missed, means a restart (P6). Strategies are selected, never a default (*Jeremy*,
2026-12-13 15:38). **S1 is decided. S2-S7 are on trial** (*Jeremy*, 2026-12-13 15:49: "worth trying"; **the
takeaway: the Player needs a number of strategies to use**, so the set grows: a new one is added when a fight shows
a pattern none of these fits, with its fit, its steps and its round-1 condition). Each won or lost set fight's
report names the strategy used, so the trial shows which earn their place.

- **S1 Wall and burn** (*Jeremy*, 2026-12-13): **fits** many melee foes plus enemy casters, little magic resistance.
  (1) Resist on the whole party (Resist Fire against fire-casters). (2) Blade Barrier walls keep their melee from
  swarming us (the computer won't step into one). (3) The magic-user destroys them from range with area spells
  (Delayed Blast Fireball, Fireballs, Cones), ours caught under the resist if need be. (4) Enemy casters first.
  (5) Clerics heal (P10); fighters hold the front. **The ground first** (`thinking.md` question 3): the walls and the funnel need a
  place with one front. **Round-1 condition:** the walls up where their melee must come through,
  and the first area spell begun.
- **Interrupt the casters** (*Jeremy*, 2026-12-17): enemy casters don't act first: initiative interleaves, and their Fireballs and Holds are delayed casts that a hit before or during the cast breaks. Round 1: Stinking Cloud, Magic Missiles and arrows on the enemy casters, from members out of reach, as early as possible.
- **S2 Silence the choir** (trial): **fits** enemy casters standing together (three or more within 1 square of one
  foe), few melee. Silence on the foe beside them likeliest to fail his save (Otto's Dance first where known: a dancer
  rolls 1), then blows and missiles on the silenced. Sources: the primers' rule 3 (*code*, lookups.md 2026-12-12).
  **Round-1 condition:** Silence landed (the carrier failed).
- **S3 Hold and cut** (trial; *Jeremy*, 2026-12-17: **every Hold uses all its targets and always includes each deadliest foe still free (two free: both + 1 other; one free: it + 2 others), round after round, until they are held; then mop up**): **fits** a few strong humanoids or monsters with no hold immunity and low magic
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
- **S8 Fall back out of sight** (*Jeremy*, 2026-12-15; the breach 13 Dec and Moander's cult entrance 15 Dec): **fits** a
  start in a pocket, corner or pincer the designer chose, enemy casters who can see us, and walls or a gap near. **How:**
  on the first turn everyone who can moves behind the walls, out of the casters' line of sight; those who can't get
  clear this turn DELAY. Then strike what comes into view (DBF into a group), free held members with Dispel Magic, heal
  the low, step out of any blade square. *Code* (Pools rebuild, read only): every enemy spell needs a clear line from
  caster to target or square; Blade Barrier's range is only 3 squares and Hold Person's 6, so distance alone also
  stops them; the AI never steps into a blade square. **Condition:** nobody in the casters' sight at the end of
  round 1. **Rule:** when the estimate's set-up says the start is a trap of position, the first try must leave that
  position; rearranging inside it doesn't count. After 3 losses on the same ground the next plan changes the ground,
  not the opening.
  **The order** (*Jeremy*, 2026-12-17, Treasures' Geildarr part 1): the front line DELAYs until the back line is out of the way;
  after the fall-back the magic-users DELAY until the front line is clear of the blast, then Fireball the foes
  following through the gap (indoors the blast reaches 3 squares). The fight tool doesn't move the party: the Player plans the fall-back by hand.

**Choosing:** not a lookup. Question 5 of the estimate (`docs/core/principles.md`) compares two or three options (a position plus a way of
fighting) on what wins; these strategies are the menu it draws on. (The fixed order of choice, on trial from 15:49,
was dropped at 16:54: a table is brute force again.)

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
