# The Player's fight doctrine

How to fight, in layers (Jeremy 2026-12-01 20:44 through the Lead: generic combat first, then enemy types, then each
game and each set battle). The decision core (`tools/original_player/doctrine.py`) reads layers 0-2 every round and
cites a rule id for each choice (the field file and the turn report print it); a set battle's supplement is read at its
door. Every line keeps its source: *Jeremy*, *seen* (the original, a named run), *code* (the game's code), *book*
(manual, cluebook), *players*. Where two rules clash the earlier one wins. First cut by Player 85 (2026-12-01); layer 2 is
to be redrafted from sources (cluebook, veteran write-ups) for Jeremy to correct (Player 86).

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

## Layer 2: enemy types (first cut; to be redrafted from sources, Player 86)

- **E1 Weak masses** (under 1 HD: kobolds, goblins, most orcs): weapons only, fighters placed for the sweep; Sleep or
  Fireball only when the mass would reach the casters before the fighters thin it. *Jeremy* (2026-12-01 19:34)
- **E2 Regenerators** (trolls): Stinking Cloud first, kill them fast, and **a caster stands on each fallen troll's
  square** while the fight lasts (otherwise it rises at full HP); a helpless troll is finished only where someone can
  then hold its square; a fallen troll under our cloud: stand beside it and step on when the cloud lifts. *Jeremy*
  (poolrad Inbox 2026-11-30 12:22, 2026-12-01 20:11) + *seen* (p84l1, p84m1 field f02_r04)
- **E3 Drainers and paralysers** (wights, wraiths, spectres, ghouls): TURN, then Fireball and Magic Missile from range;
  magic weapons only on drainers; reload on any drain. *Jeremy* (poolrad Inbox 2026-11-30 16:15-19:28)
- **E4 Enemy casters:** the first target of a disabler (Hold Person, Stinking Cloud), before any crowd; Magic Missile
  interrupts a cast. *Jeremy* (Bane's Mace, 2026-11-27) + *book*
- **E5 Big single brutes** (ogres, giants, boars, ettins): Sleep where their level allows (ogres sometimes), else gang up
  three; Fireball a pack of them. *Jeremy* (2026-12-01 20:11: the boars) + *seen* (Combat Chat 34)
  **A boar fighting on** (downed at 0 HP, back up at 1-6 HP for 1d4+1 rounds, effect 95) is killed before its timer
  ends: everyone in reach strikes it, a fighter with only weak foes beside him walks to it, a magic-user's Magic Missile
  if none reaches; when the timer ends with it standing, Pool's original frees the effect twice and stops with "Runtime
  error 204" (original-bugs.md #23). *code* (GAME.OVR 0x2AEEA+0x135, FxEngine's RemoveEffect; Player 86) + *seen*
  (p85c1, p85d1, p85e1)
- **E6 Breathers and area casters:** spread the party out of one blast. *book* (Cluebook)
- **E7 Poison and petrifiers** (scorpions, basilisk): disable before contact (Stinking Cloud); never trade blows. *Jeremy*
- **E8 Ranged and siege** (archers, the ballista): their volley comes before contact; cure the party up before it, spread
  out, close fast or fight from cover. *seen* (p84i1, p85c1: 2-21 each)
- **E9 Mixed waves:** the next wave starts from what this one left: keep cures and the next wave's spells; cure between
  waves (CONTINUE rounds) the members below half first, then everyone toward three quarters (X2: a known wave comes).
  *Jeremy* (2026-12-01, the throne room) + *seen* (p85e1: the third wave began at 106 HP after cures below half only)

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
