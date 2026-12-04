# The Player's fight doctrine

How to fight, in layers (Jeremy 2026-12-01 20:44 through the Lead: generic combat first, then enemy types, then each
game and each set battle). The decision core (`tools/original_player/doctrine.py`) reads layers 0-2 every round and
cites a rule id for each choice (the field file and the turn report print it); a set battle's supplement is read at its
door. Every line keeps its source: *Jeremy*, *seen* (the original, a named run), *code* (the game's code), *book*
(manual, cluebook), *players*. Where two rules clash the earlier one wins. First cut by Player 85 (2026-12-01); layer 2
redrafted from sources by Player 86 (2026-12-02) for Jeremy to correct.

## Layer 0: party combat, any game (as far as it carries)

- **P1 Disable before damage:** a foe asleep, held or nauseated deals nothing and dies to one blow; damage spells come
  after the dangerous are out of the fight. *Jeremy* (playbook 5 "Attacking", his play 2026-11-22)
- **P2 Focus:** put the blows on one dangerous foe at a time; finish the helpless before they wake. *book* + *Jeremy*
- **P3 Protect the casters:** a line in front, the casters behind it and out of reach; nobody alone. *Jeremy*
- **P4 Every member's turn counts:** nobody idle while a foe that deserves his spell or blow stands. *Jeremy*
- **P5 Spend in proportion to the threat:** weapons on the weak, spells on the dangerous, consumables on what spells
  can't cover; a won fight that cost the next fight's spells is a loss deferred. *Jeremy* (2026-12-01 19:34, 20:01)
- **P6 Reload is a tactic:** save at a hard fight's door with spells whole; reload the moment a try is clearly lost (a
  death, a drain, the opening failed). *Jeremy* (playbook "Reload is a tactic"; poolrad Inbox 2026-12-01 19:28)
  A reloaded death is a loss, not a stop; stop for review after five losses at one fight, or at a death that would
  stand. *Jeremy* (Decisions 2026-12-03 11:55)
- **P7 Haste ages:** every Haste cast ages each target a year ("<NAME> AGES"; the matrix, Combat 44; Card p.2), and the
  party carries on through the series. Haste only for a boss or a fight already lost without it (the route's named
  fights), never on bands or patrols, and on the fewest members that need it; the Potion of Speed counts the same.
  Each run's end lists every Haste cast and each member's age against the next age category. *Jeremy* (Decisions 2026-12-03 13:05)
  If ageing ever threatens a member, Jeremy allows editing the age back in the save (as the CON restore): ask the Lead first. *Jeremy* (2026-12-03 13:10)
  **Not in Curse (Jeremy, 2026-12-04 13:05):** Curse's Haste ages nobody (Player 117: Talonius' Haste routine, and no age byte moved in six records), so in Curse Haste has no limit. P7 holds for Pool and any game where Haste ages.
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
- **M6 Area shapes:** Sleep: the 3x3 around the aim, 4d4 hit dice (1 HD costs 1 ... 4 HD costs 6; nothing over 4 HD
  but a level-5 monster), the caster too if inside: aim 2+ squares off. Stinking Cloud: 2x2 (the aim, right, below,
  below-right), range 3. Fireball: every square with dx²+dy² <= 10 from the aim (radius 3), caster level d6. Lightning
  Bolt: a line (bounces off walls). *code* + *seen* (spell lab, Combat Chat 33-34; p41g1) -> no ally inside, ever.
- **M7 Helpless foes:** asleep (5 rounds a caster level), held (cleric 4 + 1 a level), nauseated (d4+1 rounds): any one
  blow kills; they wake on time. *code* (GAME.OVR 0xF6C0)
- **M8 Disablers by kind:** Hold Person only on persons (one-square humans, humanoids: not undead, trolls, beasts);
  Sleep and Hold never on undead; Stinking Cloud on anything that breathes. *Jeremy* + *seen* (his 4:2 wights)
- **M9 Morale and fleeing:** foes break and run; fleeing foes needn't be chased unless they're the fight's goal; turned
  undead flee and don't fight back. *seen* (p37g1, p57i5) + *Jeremy* (2026-11-26 16:25)
- **M10 Turning undead:** a cleric's TURN in round 1, against dangerous undead only (drainers, paralysers). *Jeremy*
- **M11 Rest and memorize:** spells come back only by resting; a camp can be interrupted; memorize for the next fight,
  not the walk. *Jeremy* (2026-12-01 18:40)
- **M12 The line and the back rank:** four in front protect the back; fighters guard only when nothing is in reach;
  movement 6 from heavy armour is normal, load below what the armour gives is not. *Jeremy* (playbook 5; 2026-12-01 20:44)

## Layer 2: enemy types (redrafted from sources by Player 86, 2026-12-02, for Jeremy to correct)

Each line names its source: *book* is SSI's Cluebook (George MacDonald) and the Adventurer's Journal as summarised in
ai-business-ideas `research/pool-of-radiance-strategy.md` section 7; *players* the veteran write-ups listed there and
read again on 2026-12-02 (the CRPG Addict, GameBanshee, the GOG forum); *code* the game's code (GAME.OVR, or Talonius'
v1.3 rebuild read only); *seen* our runs; *Jeremy* his play and rulings. Ids E1-E9 keep their meaning (the core cites
them); E10-E12 are new.

- **E1 Weak masses** (under 1 HD: kobolds, goblins, orcs, hobgoblins and their leaders).
  - Weapons, fighters placed where most of them touch him (the sweep: a blow a level). *code* + *Jeremy* (2026-12-01)
  - The leaders (two attacks) are the mass's danger: Sleep or Hold Person on them, not on the rank and file; Sleep when
    the mass would reach the casters before the fighters thin it (Sleep has no save; short range; it can catch our own
    front). *Jeremy* (his play 2026-11-22: the 44 orcs) + *book*
  - A short line with its flanks on walls, a doorway or corridor when outnumbered (about four can reach us there).
    *book* + *players* (the CRPG Addict)
  - Hold Person on the front rank blocks the ranks behind it; the hobgoblin leaders carry bows: go to them rather
    than wait. *book* + *players* (the CRPG Addict)
  - Kobolds pick up weapons (the envoys' wave): don't leave weapons lying where they stand. *seen* (the Lead, p85)
- **E2 Regenerators** (trolls).
  - Stinking Cloud first on the trolls touching us; kill them fast and together, the one in contact first. *Jeremy*
  - The book's way (the Slums): the two best-AC fighters hold the trolls' companions (ogres) at the front; everyone
    else, a square back, puts missiles and spells on the trolls; bring the trolls down at about the same time. *book*
  - A troll downed by weapons rises at full HP 3d6 rounds later unless a figure stands on its square (either square
    of its corner holds it); it then tries again every round. **A troll downed by fire or acid stays down** (Fireball,
    burning oil). *code* (rebuild EffTrollBurn / EffTrollReturn: to confirm in the original) + *book* + *seen*
    (Chat 51; p40t1; p84l1)
  - A caster stands on each fallen troll's square while the fight lasts; a helpless troll is finished only where
    someone can then hold its square; a fallen troll under our cloud: stand beside it, step on when the cloud lifts.
    *Jeremy* (2026-11-30 12:22, 2026-12-01 20:11) + *seen* (p84m1 f02_r04)
- **E3 Drainers and paralysers** (wights, wraiths, spectres, vampires; ghouls, ghasts).
  - TURN in round 1, then Fireball the turned ones as they flee (the mummies: TURN, two Fireballs, 0 HP). *Jeremy*
    A veteran's refinement: TURN late in the round, once the fighters touch them, so they strike as the undead run.
    *players* (the CRPG Addict; untried here)
  - Drainers before casters: a drained level comes back by Restoration but not its XP. *players* (the CRPG Addict)
  - Sleep and Hold Person never on undead (UNAFFECTED on the wight and both ghouls at 4:2). *Jeremy* + *seen*
  - Only silver or magic weapons hurt wights and their betters: magic weapons in the fighters' hands, Magic Missile
    from the casters. *code* + *book*
  - Ghouls paralyse on a hit (elves are immune): kill them first or walk around them (a step past one draws its free
    blow; lab check 544). Protection from Evil and Prayer for the saves. *book* + *seen* + *code*
  - Fight drainers just after training (a restored level only brings XP to the level's floor); reload on any drain.
    *book* + *Jeremy*
  - Skeletons and zombies are fought, not turned (turned ones run and must be run down). *Jeremy* (2026-11-26)
  - The graveyard's spectres raise their kind again: kill every one of a kind and its spectre. *book*
- **E4 Enemy casters** (magic-users, clerics, driders, the envoys).
  - A hit before its turn loses its spell; Magic Missile never misses: Missile them every round they cast. *book*
  - An enemy caster with Hold Person (or any disabler) is the first target of our disablers, before any crowd; others
    come after the foes in contact. *Jeremy* (Bane's Mace 2026-11-27; corrected 2026-11-22)
  - Spread out against their area spells; Fireball a group of them; nobody alone round a corner (Hold Person takes
    the lone one). *book* + *players* (the CRPG Addict). Left out on purpose: stepping beside a caster and back to
    draw its free blow (Jeremy's no-exploits list, research section "Jeremy's direction").
- **E5 Big single brutes** (ogres, giants, boars, ettins, wyverns).
  - Sleep where their level allows (4 HD and under: ogres are 4+1, sometimes); else three on one (the third strikes
    its rear). *code* (M6) + *seen* (Combat Chat 34)
  - Fireball a pack of them (the ballista wave's boars). *Jeremy* (2026-12-01 20:11)
  - **A boar fighting on** (downed at 0 HP, back up at 1-6 HP for 1d4+1 rounds, effect 95) is killed before its timer
    ends: everyone in reach strikes it, a fighter with only weak foes beside him walks to it, a magic-user's Magic
    Missile if none reaches; when the timer ends with it standing, Pool's original frees the effect twice and stops with
    "Runtime error 204" (original-bugs.md #23). *code* (GAME.OVR 0x2AEEA+0x135, FxEngine's RemoveEffect; Player 86) +
    *seen* (p85c1, p85d1, p85e1)
- **E6 Breathers and area attackers** (dragons, the beholder-kin of later games): spread the party so one blast takes
  one or two; the casters not beside each other. *book*
- **E7 Poisoners and petrifiers** (scorpions, giant spiders, snakes; basilisk, medusa).
  - Disable before contact (Stinking Cloud in round 1: the basilisk at 2:15 died helpless); never trade blows; the
    poisoners before the others (poison kills unless a temple or Slow Poison is near). *Jeremy* + *players* (the
    CRPG Addict)
  - A readied mirror reflects the gaze; spells that raise saves first (Prayer, Protection from Evil). *code* + *book*
  - Slow Poison or Neutralize in hand before the scorpions (Sokal Keep). *book*
- **E8 Ranged and siege** (archers, the ballista, kobold and hobgoblin bowmen).
  - When only they shoot, close at once (a missile can't be fired with a foe adjacent); when only we shoot, start at
    range and let them come. *book*
  - Sleep and Hold Person on the archers and the front rank behind which they stand; Sokal Keep's archers run out of
    arrows after about four rounds. *book*
  - A volley before contact (the ballista: 2-21 each): cure the party up before it and spread out. *seen* (p84i1, p85c1)
- **E9 Waves** (the kobold throne room, the nomads, Podol Plaza's crowd).
  - CONTINUE a round to cure before the next wave, everyone toward three quarters when a wave is known to come (the
    book's "Continue Combat to heal"). *book* + *seen* (p85e1: the third wave began at 106 HP after cures below half)
  - Keep the next wave's spells: a wave won with every spell spent is a loss deferred (P5). *Jeremy*
- **E10 Special movers** (phase spiders, displacer beasts, quicklings): phase spiders are hit only as they move:
  GUARD (or DELAY) and strike as they come; poison: as E7. *book*
- **E11 Thri-kreen** (western wilderness): the worst random band there (paralysing bites, they dodge missiles): avoid
  (X4) or fight them disabled (Sleep is out at their level: Stinking Cloud, Hold Person doesn't take). *book* + *code*
  (rebuild EffKreenDodge: 60% against missiles)
- **E12 Talk first** (intelligent bands, patrols): PARLAY, then ABUSIVE scares off the nasty ones, NICE passes the
  neutral; Sokal's skeletons, Valjevo's patrols and the lizard men have words or answers that avoid the fight. *book*

## Expedition (before and between fights)

- **X1 Memorize for the trip's hard fight**, rest outside it (town, a known safe square, the wilderness). *Jeremy*
- **X2 Cure before a known hard fight**, not every scratch on the walk; a member down ends the trip unless a cure in
  hand brings him over half at once. *Jeremy* (post rules; 2026-12-01)
- **X3 The pre-fight check at the door** (`precheck`): armed, best weapon readied, picks memorized, SEARCH off outside a
  marked area, no load below the armour's movement. *Jeremy* (Methods 8 audit; 2026-12-01 20:31, 20:44)
- **X4 Avoid what isn't worth it:** bands spotted or surprised: WAIT; face to face: FLEE; bloodthirsty: fight; trash
  fights take no spells. *Jeremy*
- **X5 Consumables per trip:** the Lead's budget a stretch (this one: Potions of Healing ALWYN 3, TOMAS 3, GARRET 1;
  FAELAR's 2 and NESSA's 1 Cure Light Wounds scroll lines); Extra Healing, Speed, Giant Strength, Restoration and
  Prayer scrolls kept for the endgame. *Jeremy* (Gold Box Guide 13) + the Lead (2026-12-01 20:01)

## Layer 3: supplements (each game, each set battle)

A game's specifics live in `docs/strategy/<game>.md`; a set battle gets a section there written as a **plan, not a key
script**: the goal of each round or wave, and what to do if it fails (a cloud missed, a caster hit first). Pool's first:

**The kobold throne room** (8:13 4,3, event 9; three fights back to back, no camp; *Jeremy* 2026-12-01 18:40-20:11,
*seen* p84, p85c1):
- Door: rest outside (8:27 6,16), memorize Sleep/Stinking Cloud/Fireball/Haste; Haste from camp at the door; save.
- Horde (4 trolls, ~35 kobolds, 11 leaders). Goal round 1: every troll touching us clouded (two clouds), Prayer up,
  fighters on the trolls. Round 2-3: the trolls fall; a caster onto each fallen troll's square at once; the Fireball on
  the biggest kobold-and-troll bunch clear of us. If a cloud misses: gang the fighters on that troll, the second caster
  clouds it next. Won when all four trolls are down together (p85c1: round 6, nobody down).
- Between waves: cure the members below half, and DURGIN-type front members to near full: the volley comes first.
- Ballista wave (a volley 2-21 each, then boars and kobolds): Fireball the boars (with kobolds behind them), weapons on
  the rest; Sleep the boars if a Fireball is gone; cure whoever the volley left under a third at once.
- Envoys: Hold Person on the power hitters; weapons on the kobolds (E1, not Sleep).

**The finale: the 12 guards and Tyranthraxus** (5:7: the guards at 3,8, then Tyranthraxus with no camp between;
written by Player 88, 2026-12-02, before the first try, from poolrad.md "The finale (5:7)", its Inbox, Jeremy's win
(*Jeremy* 2026-11-28) and Players 43-50 (*seen*); party A: DURGIN F6/T6, GARRET F7, FAELAR F6/MU6 the fighters;
ALWYN, TOMAS C6; NESSA MU6. No Genheeris (the Lead, 2026-12-02 07:58)):
- **Door (5:7 3,6):** rested; clerics 5 Cure Light Wounds, 5 Hold Person, 2 Prayer each; NESSA 4 Charm Person,
  2 Stinking Cloud, Haste, Hold Person; FAELAR 3 Magic Missile and a Shield, 2 Stinking Cloud, 2 Hold Person (no
  Sleep: 8th-level guards). Movement 6+ by the fight's rule (ledger.fight_movement; Jeremy: 6 from armour is
  fine). Party order fighters first and the frail out of his breath: DURGIN, GARRET (the sturdiest 2nd: his breath
  takes slot 2 in about half his first rounds), FAELAR, NESSA, TOMAS, ALWYN (slots 4-5 never caught, 6 a third of
  the time: the 41-HP cleric there, not NESSA's 29). Save at the door.
- **Guards (12 fighters 8, 87 HP; they start in contact, a 2-cell doorway behind our back row):** goal
  rounds 1-2: every guard touching us held or clouded (M7, M8): both clerics' Hold Person on the guards touching a
  member (3 a cast, about 60% fail), the magic-users' clouds on guards touching ours with no member in the cloud and
  no overlap, NESSA's Charm Person on a free guard beside the line; FAELAR's Wand of Paralyzation on a free guard;
  then **a blow from every fighter on a held or clouded guard beside him** (a held foe dies to one blow). Rounds 3+:
  Hold Person on the next free guards, blows on the held. If a hold fails: the next caster takes the same guard; if a
  caster is touched: Hold Person on whoever touches him before anything else (a hit loses the cast, M1). Healing
  potions and cures to a fighter under half at once.
- **The guards' last rounds (two or three guards left, all held or clouded):** Haste (NESSA, on the party: about 9
  rounds), Prayer (both clerics), the Potion of Giant Strength on GARRET, the Potion of Speed on DURGIN if Haste
  failed; then end the fight: idle rounds run the Haste down. Take the pile's **12 Rings of Protection +3** (weight 0).
- **Tyranthraxus (80 HP, AC 0 (-4 in Player 49's notes), THAC0 5, three attacks, lightning breath, fear; resists every spell in
  the original: only blows count):** the vote: everyone ATTACK. Round 1: every member READYs a ring (keeps the turn:
  +3 to saves against breath and fear; AC 3 better for those without magic body armour) and the fighters close.
  Then **DURGIN, GARRET and FAELAR strike every round**; ALWYN and TOMAS cure the fighters (a fighter under 20 first)
  and stay off his lines (no caster in his reach; his breath killed members at him and two squares off); NESSA
  keeps away (spells are wasted on him). If a fighter falls: the clerics bandage or cure him only when it puts him
  back in reach of a blow; otherwise blows go on. **Reload fast on a clearly lost try** (two fighters down with him
  above half).
- Spend everything here (the Lead, 07:59): Extra Healing and Healing potions, Speed, Giant Strength, the scrolls'
  Prayer and Hold Person (ALWYN), FAELAR's Stinking Cloud scroll and Lightning Bolt wand on the guards. The Manual
  of Bodily Health stays unread.
- *Tried* (Player 88, p88j1 a loss, p88k1 won): the guards fell with nobody dead both times. **Correction to the order
  above:** with six members his lines from 27,13 run N through slots 1 and 6, NW through 2 and 5, NE through 3; only
  slot 4 (26,11) is off them all (one run, p88j1 f02_r01: the NW breath, GARRET 49 -> 9, TOMAS in slot 5 dead; second
  look wanted). p88k1 put GARRET and ALWYN (the two who outlive a saved 40) on the NW line and had no opening breath;
  his blows killed FAELAR (18 HP, slot 3) and DURGIN (39) in two rounds while the fighters and clerics took him 80 ->
  0 in three: cure the front fighters to full before ending the guards' fight (keep the last guards held, not killed).
- *Tried* (Player 89, five tries for a deathless win, none): FAELAR (AC 3) died in slot 3 in the guards' round 1
  (p89b1): the order DURGIN, GARRET, TOMAS, NESSA, ALWYN, FAELAR from then; touched clerics lose CAST for the round,
  so round 1's two clouds from the back row and the Wand of Paralyzation carry the guards (p89d1, p89e1: nobody down);
  hold, don't charm (charmed guards stood as allies and the tool ended the cure rounds, p89d1); with the party cured
  and hasted, his opening breath still took the N line (slots 1 and 6: DURGIN 31 dead, FAELAR dying, p89e1) or the NW
  one at half HP (p89d1): the opening breath, not our play, decides a deathless finale.
