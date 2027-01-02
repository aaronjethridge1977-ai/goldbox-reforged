# Gold Box Players' Guide

**Read `docs/strategy/fight-card.md` first** (Jeremy's fight rules on one page; it wins over anything here).

Tactics for SSI's Gold Box games, in the order you meet them as you play. Pool of Radiance's route, hard fights and
treasure are in `docs/strategy/poolrad.md`. Rewritten by Gold Box Guide 1 (2026-11-20) with Jeremy, section by
section. New lessons go in the Inbox at the end; the Lead folds them in daily.

## 0. How to read this guide

- **Tags** at the end of each line: *seen* (seen in the original game, DOSBox runs); *code* (read in the original's code:
  GAME.OVR, START.EXE, ECL scripts); *book* (the game's manual, reference card, cluebook or Adventurer's Journal,
  paraphrased); *players* (human players online, with links); *Jeremy* (a human player's experience, applied as a rule).
- **unconfirmed** marks a line nobody has checked yet. Each one is listed on the board as a request.
- **Brackets** after the tag say where the line was learnt (run, save, code address). They're for the lanes; players
  can skip them.
- **(Pool)** marks a rule read from Pool's own data. Later Gold Box games may change it: check each game.
- **Two rules above all:** audit the party before every hard fight (section 4), and reload on anything a human would
  reload for (section 6). *Jeremy*

## The Gold Box method (provisional)

Written by Gold Box Guide 15 (2026-11-29) with Jeremy, from Pool's party B (Players 70-73: M1-M5 passed, the box room
won at M6 with no deaths, the four single-class members ~11,000 XP at M5 against party A's ~5,000). **Provisional until
the party passes M10** (the troll room, Pool); then final for every game (Jeremy, 2026-11-29 08:49). Each step is
built per game, in this order: the next step needs the one before.

1. **Read the game's data first.** Its scripts (every TREASURE, LOAD_MON and flag: `tools/ecl.py`), its monster and
   item records, its rewards. Walkthroughs fill gaps; the game's data decides. *code*
2. **Find where the game gives experience, in its code.** Pool: mostly treasure (the coins' gold, a gem 250, jewellery
   2,200, 400 a plus; counted on finding), and its quest rewards are treasure finds (City Hall). Each later game is
   checked, not assumed. That rule sets the whole strategy. *code* (Pool: `scripts/combat/spoils.gd`, ECL3 block 8)
3. **Chart it:** every treasure and reward with its XP, by area (`strategy/poolrad-treasure-xp.md`); what's hidden and
   how it's found (Pool: 15 finds with SEARCH on; answers such as OPEN, HAUGHTY); the random bands' XP and loot (the
   hunting list, `strategy/poolrad-hunting.md`: they grow with PARTY_STRENGTH and rarely pay). *code*
4. **The party spec** (*Jeremy*, 2026-12-13 13:08, through the Lead; **replaces the CON-only spec below**): **every
   party starts with all six abilities at the race and class maximum** (by creation or a save edit), checked from the
   saved records, and the Player checks what the game recalculates (HP, slots, saves). Done for Pools' party at 11:45
   (Player 166). Earlier spec, kept for the record: (*Jeremy*, 2026-11-28 19:48, 2026-11-29 09:52): CON 15+ and maximum first-level HP, by MODIFY,
   nothing else (this is the exception to "don't inflate" in section 1: HP is what parties run short of); checked from
   the saved records. Multi-class members run at about half the experience and HP of the single-classes in the early
   tiers: plan the front line on single-classes.
5. **The route, by spell lines and treasure** (`strategy/poolrad-xp-route.md`): tiers entered at the experience that
   unlocks their spells; in each tier the treasure first, then what's winnable; a hard optional fight waits for the spell
   that makes it easy when no reward needs it (the trolls for Fireball). An XP projection a member, tier by tier. *Jeremy*
6. **Markers gate it** (`strategy/poolrad-markers.md`): each stop ends at a marker proved by the game's own state (each
   pile's flag, or its text where no flag is its own; the reward's flag), an experience floor (90% of the projection)
   and the party grade. The next stop can't start until the marker passes; leaving the route needs the Lead or Jeremy.
   **Prove by flags, not by text, where a flag exists:** text before a PRESS RETURN can miss the logs (Pool's M6). *Jeremy*
7. **Check in at every marker** (`strategy/route-log.md`): pass or fail, a party summary (a row a member), the piles
   missing, the losses with their films (`strategy/losses.md`, Jeremy's review). On a fail: stop, fix, check again. *Jeremy*
8. **When a fight keeps being lost, in this order:** is the party at the marker's floor? Is anything left behind (the
   save against the chart; the gear and spell plans, steps 10-11: is everyone wearing the plan's best and memorizing the plan's spells)? Are the tools right (Pool: clouds that never expired, a rest that left the slots empty)?
   Only then the tactics, with Jeremy's review of the films. *seen* (party A, 2026-11-29)
   **Fail fast** (*Jeremy*, 2026-12-13): a try stops at the first death; a set fight allows up to 5 round-1 restarts,
   each with a new seed, counted apart from tries (doctrine P6). **Change the plan after two losses**, and stop for the
   Lead after three failed changes (the trial stuck rule).
9. **Experience comes from treasure, then fights, then (a little) bands** (section 6): bands only to close a small gap.
10. **The equipment plan, at the start of every game** (*Jeremy*, 2026-12-04 21:15): list every item the game holds (its
   fixed treasure, shop stocks and rewards, from the item records and scripts; walkthroughs fill gaps) and plan who wears
   what and when: not "put the best X on Y" but "go to place P at tier T, get X, put it on Y". The route (step 5) carries
   the pickups; each marker (step 6) checks them taken and worn, with each member's AC from the game's sheet. Learned the
   hard way in Curse: Tyranthraxus faced with ACs 2-3 while two Plate Mail +3, two Shields +2 and the Cloak of
   Displacement were left in the Pit and the Wizard's Tower, and two Plate Mail +2 sat in packs.
11. **The spell plan, at the start of every game** (*Jeremy*, 2026-12-04 21:15): read the whole spell list (the game's
   own table, effects from its code), and plan the casting strategy for the whole game: which spells each caster learns
   (scrolls to find or buy, and where), what to memorize for each tier and each hard fight, and what each one does to
   the game's known foes. Learned in Curse: neither magic-user knew Cloudkill, which kills or forces a save on every
   foe of level 6 or less and can't touch a party of level 7 or more.
12. **Train first, and keep training** (*Jeremy*, 2026-12-13): at every hall, train until it says "not enough
   experience"; **nobody leaves a hall with a purple name** (ready to train).
13. **Every spell a set fight needs is available at its start** (*Jeremy*, 2026-12-15, restating 2026-12-13): spend
   freely before it, every caster's attack spells from round 1, when a rest and memorizing fit in between; no casters
   on GUARD, no melee grinds; hoard only what the set fight needs and can't be got back (doctrine P9).
14. **Before every set fight: the whole spell list against the foe sheet, and a strategy chosen from it** (*Jeremy*,
   2026-12-13): each caster's known spells, not the last loadout (Blade Barrier sat unused all day in Pools); the
   strategy from doctrine section S (S1 "wall and burn" is Jeremy's; S2-S7 on trial, 2026-12-13 15:49: the Player needs a number of strategies). **Haste only when
   absolutely necessary** (in Pools it ages every target a year).
15. **Read the fight before the spells: positions first** (*Jeremy*, 2026-12-13 16:33): before every hard fight, and again
   at round 1, the whole board, the fronts (never two), the ground (walls at the back and flanks, an opening as wide
   as the front line), the sight lines, the moves in turn order, the barriers and the funnel, the casters first, and the
   danger check every round. **The method is `core/principles.md` (Principles of CRPG Party Warfare: the commander's estimate, the strategies), with `core/gold-box.md` for this family** (read before every
   planned fight and when stuck); doctrine P10 the danger check. "Up to now, we've been brute forcing it."

## 1. Making the party

**Shape**
- **Six characters.** Count story NPCs as a bonus when they join, not as part of the plan. *Jeremy* The game allows up
  to 2 NPCs beyond the six. *book* (Manual)
- **Build for the game at hand;** before importing a party into the next game, check that game's race and level limits.
  Carrying one party through the whole series is not the goal; importing a finished party is a feature to test. *Jeremy*
  (2026-11-20)
- **The series party** (Jeremy, 2026-11-22, a curiosity run): two human fighters (one becomes a paladin in Curse), two
  human clerics, two human magic-users, no thief; scores, the paladin's timing and each game's cost in
  `docs/strategy/series-party.md`.
- **Roles to cover within the six:** about four members who can fight in the line, two cleric casters, two magic-user
  casters, two bows and a thief. Multi-classes let one member fill two roles. Give one member exceptional Strength.
  *book* (Cluebook)
- Consider two clerics: they share the healing, and both can turn undead. *Jeremy*
- Don't inflate starting stats. Encounter sizes scale with how strong the party looks, so inflated stats bring bigger
  fights without the HP, spells or items to match. *book* (Cluebook)
  **Except Jeremy's party spec** (CON 15+, maximum first-level HP by MODIFY: the method, step 4). *Jeremy* (2026-11-29)
- Check the game's training caps before choosing classes. Where the caps are low, multi-class demi-humans give up almost
  nothing. (Pool) Fighter 8, thief 9, cleric 6, magic-user 6. *book* (Manual)
  (Silver Blades) Every human class 15, thieves 18 in every race; the demi-human limits are Curse's (below). *book*
  (Silver Blades Journal p.47; strategy/silver-blades.md section 1)
  (Pools) Humans and thieves to **40** (the Cluebook; the Journal prints "max"); every demi-human limit unchanged, so the
  books say to use demi-humans only as thieves. *book* (Pools Cluebook p.1; Journal p.48; strategy/pools-of-darkness.md section 1)
- (Silver Blades) **New characters start at level 8** (magic-users 9, thieves 10); a demi-human whose limit is lower
  starts at its limit and never trains. A new party arrives about as strong as an imported one. *book* (Silver Blades
  Journal p.5)
- (Pools) **New characters start with 1,500,001 XP** (about level 14: paladin 12 to thief 16); a demi-human starts at
  its limit. Players: with +2 and +3 gear; an imported Silver Blades party arrives one XP short of 16 with all its gear.
  *book* (Pools Journal p.5; Card panel 6) + *players* (strategy/pools-of-darkness.md section 1)
- (Pool) Four classes only: cleric, fighter, magic-user, thief; no paladins or rangers, and no dual-classing (both come
  with Curse of the Azure Bonds). *book* (Pool Manual) + *players* ([GameBanshee, Curse party creation](https://www.gamebanshee.com/curseoftheazurebonds/walkthrough/partycreation.php))

**Races**
- **Choose classes first, then the races that make them work.** Pick the classes the party needs, then for each member
  the race that allows that class or multi-class. *Jeremy*
- **Demi-humans have level limits by race and class; humans have none.** For a party carried through the series these
  limits are the main thing to weigh. *Jeremy* (Pool) Dwarf fighter 9; elf fighter 7, magic-user 11; gnome fighter 6;
  half-elf fighter 8, magic-user 8; halfling fighter 6; thieves unlimited in every race. *book* (Pool Manual p.5)
  (Pool) **The training hall enforces them** (no table: compare-and-branch code), fighters only plus the half-elf
  cleric, by Strength 18+ / 17 / 16 or less: dwarf 9/8/7, elf 7/6/5, gnome 6/5/5, half-elf 8/7/6 (cleric 5), halfling
  6/5/4; magic-user limits aren't checked (the halls stop at 6 anyway). A capped class just isn't offered. Under the
  halls' caps (fighter 8, thief 9, cleric and magic-user 6) only the elf, gnome and halfling fighter limits (and a
  low-Strength dwarf's or half-elf's) are within reach. Ours does the same (LevelDrain.race_capped). *code* (Pool
  GAME.OVR 0x1C3F7-0x1C501; main chats 71-72)
  (Curse) Also enforced at the hall, by prime requisite 18+ / 17 / 16 or less: dwarf fighter 9/8/7; elf fighter 7/6/5,
  magic-user 11/10/9; gnome fighter 6/5/5; half-elf cleric 5, fighter and ranger 8/7/6, magic-user 8/7/6; halfling
  fighter 6/5/4; thieves, humans and half-orcs only by the XP table's top (thief 12, human cleric 10, fighter 12,
  paladin and ranger 11, magic-user 11). A capped class isn't offered ("Not Enough Experience" if nothing else can
  train). *code* + *book* (Curse GAME.OVR 0x24DDE-0x24F5B; Manual p.23; main chat 72)
  (Silver Blades) The printed limits are Curse's for every demi-human; only the top changes: humans 15 in every class,
  thieves 18. Whether its hall enforces them as printed: **unconfirmed** (request). *book* (Silver Blades Journal p.47)
  (Pools) The same demi-human numbers again; humans and thieves to 40. Whether its hall stops at 40: **unconfirmed**
  (request). *book* (Pools Journal p.48; Cluebook p.1)
- (Pool) Who may multi-class: dwarf, gnome and halfling fighter/thief; elf F/MU, F/T, MU/T, F/MU/T; half-elf as the elf
  and also with cleric. Humans are single-class. *book* (Pool Manual p.5)
- **Elves throw off Sleep and charm 90% of the time, half-elves 30%.** An elf or half-elf rolls that d100 for every
  effect put on it, but only Sleep and charm can be thrown off. *code* (START.EXE 0x2C540; effects 0x6B elf, 0x7C
  half-elf; SpecialAffects.blocks; Combat Chats 33-34) + *seen* for the half-elf (Combat Chat 33)
- Elves and half-elves find secret doors 2 in 5 instead of 1 in 5. *code* (ECL 7:22; Player 25)
- (Curse) The same multi-classes, plus the half-elf ranger and cleric/ranger; **humans dual-class** instead ("Human
  Change Class" at a hall: the old class stops, the new starts at level 1, both classes' abilities once the new level
  passes the old); **paladins** (human, lawful good, Cha 17+) and **rangers** (human or half-elf, good) are new.
  *book* (Curse Manual pp.4-8, 23; strategy/curse.md section 1)
- (Curse, Silver Blades, Pools) A multi-class's share of a fight's experience is halved (two classes) or thirded (three) whatever its caps, as in Pool: a class stopped at its racial limit still takes its part, so a dwarf fighter/thief whose fighter side is capped gains thief experience at half rate. *code*: each game's award routine reads no level or limit (Curse GAME.OVR 0x5FE7-0x61D0, Silver Blades 0x6DB0-0x6F8D, Pools 0x4A3x-0x4C31: kinds 8, 10-14, 16 halved, 9 and 15 thirded; Pool 0x58D3-0x5A26), main chat 125.
- (Silver Blades) Curse's races, classes and multi-classes unchanged. The 10% XP bonus needs **16** in the prime
  requisite (paladins Strength and Wisdom, rangers Strength, Intelligence and Wisdom); Curse's manual said 15. *book*
  (Silver Blades Journal pp.3-4)
- (Pools) Silver Blades' races and classes unchanged; the XP bonus at **16**. The Journal lets a ranger/magic-user
  dual-class cast in armour (no other dual-class magic-user may): **unconfirmed** (request). *book* (Pools Journal pp.2, 4)
- **unconfirmed** (tabletop rules; requests to the lanes): dwarves and halflings get save bonuses from Constitution.

**Each member's job**
- **Fighters** hold the front line. They wear the best AC or carry the most damage, whichever the coming fight needs,
  and re-equip when the need changes (section 4). *Jeremy* (Pool) Only fighters, and multi-classes with a fighter
  class, can shoot bows. *code* (ITEMS class mask; Combat Chat 32)
- **Clerics** are good front-line fighters. Keep their AC low with the best armour and shield they can use. They manage
  the party's HP and can't do that dead. *Jeremy*
  - (Pool) No cutting weapons (swords, arrows) and no missile weapon at all. *book* (Manual) + *code* (ITEMS; main chat
    70) + *players* ([C64-Wiki](https://c64-wiki.com/wiki/Pool_of_Radiance))
  - From Curse on: a staff sling from the rear when necessary, for instance when badly wounded. *book* (Curse reference
    card) + *Jeremy*
- **The thief:** (Pool) make it a fighter/thief, because a pure thief can't use bows (only the sling). *Jeremy* + *code*
  + *players* ([GOG forum](https://gog.com/forum/forgotten_realms_collection/shifting_class_equippables_between_games_porpod/page1))
  - It fights from the back with a bow, steps into melee only when that's safe or needed (or it is clearly stronger
    than the enemies there), and backstabs with a fighter (section 5). *Jeremy*
  - From Curse on, pure thieves use short bows. *book* (Curse reference card) + *players* (GOG forum, above)
- **Magic-users** are necessary but limited: their few spells are saved for the fights that need them. *Jeremy*
  - Early on, Sleep in any fight that could turn tricky. Aim it to catch as many enemies as possible, and two squares
    off so it misses the party: it sleeps everything in its 3x3, the caster too. *Jeremy* + *seen* (spell lab, Combat
    Chat 33)
  - Out of melee except in an emergency or to finish a sleeping or held enemy, whom one blow slays. *Jeremy*
  - Darts for rounds with no spell worth casting; don't spend them in fights that don't matter. *Jeremy*
  - (Pool) Weapons: dagger, staff and **darts** (the manual omits darts). ITEMS gives the dart (type 9) the
    magic-user's class bit (1; class bits 93: magic-user, thief, fighter, paladin), and the original's own saves show
    DARKSTAR, a pure magic-user, with darts readied, the stack going from 11 to 8. *seen* + *code* (main chat 71: the
    Player lab's saves of the original; ITEMS) + *book* (Manual) DARKSTAR (magic-user 1) unreadied and READIED his 8
    Darts again in the original's camp. *seen* (check 71, main chat 73)
- **Before importing into Curse:** items stay behind (money becomes 300 platinum each); give every demi-human fighter
  18 Strength (two fighter levels in Curse); a human's 17 in a second class's prime requisite keeps a later dual-class
  open; have at least one woman (Hap's Swanmays). *book* + *players* (strategy/curse.md section 1)
- **Before importing into Silver Blades:** it takes characters from Curse only (Pool's come through Curse); items and
  money stay behind, the party arrives with nothing and the town gives it gear. Humans have room to grow (15; thieves
  18); demi-humans keep Curse's limits, and new characters start at 8, so a demi-human already at its limit gains
  nothing by import. *book* + *players* (strategy/silver-blades.md section 1)
- **Before importing:** (Pool) fighter/thieves can be dwarf, gnome, halfling, elf or half-elf, and their fighter caps
  differ (dwarf 9, half-elf 8, elf 7, gnome and halfling 6). *book* (Pool Manual) Players report the racial limits still
  hold in Pools of Darkness while humans go far higher, which makes demi-humans weak there. *players*
  ([GameBanshee](https://gamebanshee.com/poolsofdarkness/walkthrough/gameplaynotes.php),
  [GOG forum](https://gog.com/forum/forgotten_realms_collection/pool_of_radiance_lvl_draining)) Pools of Darkness's
  human cap (40 or 18; the sources disagree): **unconfirmed**.

**Example party for Pool** (Jeremy, 2026-11-20)

| # | Character | Line | Bow | Spells | Notes |
|---|---|---|---|---|---|
| 1 | Human fighter, exceptional Strength | yes | yes | | the anchor |
| 2 | Dwarf fighter/thief | yes | yes | | the thief; fighter cap 9 |
| 3 | Human cleric | yes | | cleric | |
| 4 | Human cleric | yes | | cleric | |
| 5 | Elf fighter/magic-user | yes | yes | magic-user | fighter cap 7, magic-user 11 |
| 6 | Human magic-user | | | magic-user | |

Five in the line, three bows, two clerics, two magic-users and a thief. A party that leans on multi-classed demi-humans
(half-elf cleric/fighters, elf fighter/magic-users) is stronger early in Pool but stops early (a half-elf cleric at 5:
*players*, [GameBanshee](https://www.gamebanshee.com/poolofradiance/races.php); *code*, the hall's check, main chat 72).

## 2. Gear

**Hands and readying**
- Each member holds two things in hand: sword plus shield plus bow doesn't work. *book* (Manual)
- A bow takes both hands: it can't be readied while a sword or shield is readied, and with the bow readied neither can.
  Unready both first (camp: VIEW, ITEMS); no message says why it's refused. *seen* (main chat 67, check 114)
- Ready the arrows as well as the bow. When joining stacks of arrows (JOIN), highlight the readied stack first: the
  joined stack keeps the highlighted stack's readied flag. *seen* (main chat 67, check 116)
- **Re-equip on the battlefield when the fight changes:** VIEW, ITEMS, READY works in combat; TRADE doesn't. *book*
  (Pool Manual) **READY (or unready) in a fight is free:** it leaves the member's turn as it was, so a member can switch
  from bow to sword (or back) and still attack; USE of an item does end the turn. *code* (GAME.OVR 0x222DF: READY
  0x2250A sets no turn flag, USE 0x22AC4 does; Combat Chat 35) In a fight READY is reached from USE's item list (End to
  the item, R, then EXIT): a Ring of Protection +2 readied there lowered AC at once (4 to 2) and the member's menu came
  back with the turn unspent. *seen* (Combat Chat 38, the spell lab's ring_kob in DOSBox; Gold Box Guide 4's question)
  **Items in a fight are USEd from the items page and must be readied first:** a one-handed potion or wand needs a free
  hand (unready the shield, drink, ready it again next turn); the Javelin of Lightning (a weapon) needs the sword
  unreadied. *seen* (Gold Box Player 45, p45c1 in the original)
- When the readied arrows run out the original puts the sword back: ready the spare stack. A bow needs both hands
  (unready a Brass Mirror too). *seen* (Player 35)
- (Pool) **Bracers AC 6 are body armour that weighs nothing:** the game counts only the best body armour readied, so worn
  over Banded Mail (AC 4) they do nothing; they beat leather (AC 8) and no armour. Give them to the thief: DORN in
  leather, shield and DEX 17 goes from AC 4 to AC 2, and his thief skills don't suffer. *code* (ITEMS type 77, armour
  value AC 10 plus the item's 4) + *seen* (ARN AC -1 with them readied over Banded Mail, Player 33's graveyard save)
- **Choose weapons by expected damage:** the damage it deals and the chance to hit with it, together. *Jeremy*
- **Use a magic weapon when it's better, or when the enemy needs one.** *Jeremy*
- Fighters swap between their best-AC set and their most-damage set to suit the coming fight (section 4). *Jeremy*

**Who uses what** (Pool; *code*, ITEMS class mask, START.EXE DS:0x5D6, Combat Chat 32; a multi-class may use what any
of its classes may)

| Weapon | Shots a round | Range (squares) | Who |
|---|---|---|---|
| Bows | 2 | 16-22 | fighters only |
| Light crossbow (quarrels) | 1 | 19 | fighters only |
| Sling | 1 | 21 | fighters and thieves |
| Darts | 3 | 6 | fighters, thieves, magic-users (*seen*, main chat 71; the manual says dagger or staff only) |

Clerics have no missile weapon in Pool; from Curse on, clerics use staff slings and thieves short bows (section 1).

**What to keep** (the take rule; *Jeremy*, 2026-11-20)
- Take magic items, gems and jewellery, coins worth their weight, and anything else worth at least 100 GP. Leave the
  junk; never carry it back to town.
- Keep the arrows, quarrels and darts found in treasure; buy ammunition only when you run out. Darts are the exception:
  scarce as loot, so buy plenty for the magic-users on every town trip (section 9).
- Never sell Restoration scrolls while a level drainer lies ahead; after the last one they are sold. *Jeremy*
  (Gold Box Guide 12, 2026-11-21 20:56; corrected 2026-11-22: it was "never sell")
- Keep gems and jewellery as items rather than cash: they weigh far less than coins. *book* (Manual)
- Monsters' ordinary weapons and armour don't appear as loot; leftover missiles are stacked. *book* (Manual)

**Weight and movement**
- **Keep everyone as mobile as possible: movement 6 is the floor.** *Jeremy* Weight slows a member: sixteen items each
  meant movement 3 in fights, and loot had to be left behind; so sell spare gear on every town trip (section 9). *seen*
  (Player 27)
- **The take rule's loot piles up** (seven spare Long Bows a fighter, spare Chain Mail, platinum) until five of six move
  3: drop the plain spares before a hard fight. Stojanow's west tower room was lost 5 of 5 at movement 3 and won at
  once at 9-12. *seen* (Player 35, p34e1-e5, p35b1) (Pool) The allowance at STR 18/100 is 3000 coins' weight: over by
  more than 1024 is movement 3, 768 is 6, 512 is 9. *code* (START.EXE 0xF40; ours party_member.gd)
- **Before a fight that needs speed, leave the heavy loot:** at a pile just before a flight or a long walk, take only
  weightless items (rings); gold and armour after (the finale's guards' pile: Plate Mail +2 at 450 and the gold left
  everyone at movement 3 for Tyranthraxus' flight, p42f1-f7). *seen* + *Jeremy* (Gold Box Guide 10, 2026-11-21 15:22)
  The take rule stands, but going into the final battle (or any fight decided by speed or weight) the party carries only
  what it needs to win it; the rest is collected after. *Jeremy* (Gold Box Guide 12, 2026-11-21 20:29)
- A member carries 16 items at most. A 17th item, or one over the weight limit, is refused with no message. *seen*
  (Player 10) TRADE to a member holding 16 items fails silently: drop first. *seen* (Player 35)

**Ammunition**
- Save magic ammunition (Arrows +1 and the like) for very hard fights; a magic bow can be used any time. *Jeremy*
- (Pool) **A shot is magic when the bow is magic:** the game checks the readied bow; a magic arrow counts only when it is
  the last of its stack. So a Bow +1 lets an archer hurt wights and spectres. *code* (combat.gd `_spend_shot`, the
  original's rule as ours reproduces it; not yet seen against a magic-only enemy)

**Magic items and scrolls**

**The magic-item rule** (*Jeremy*, 2026-11-20, Gold Box Guide 2)
1. **Use before selling.** A magic item that beats what a member has readied goes to that member and is readied; the
   audit table (section 4) lists anything carried and not readied.
2. **Sell only what nobody can use better,** and keep a magic weapon (melee or bow) for every member who fights: some
   enemies are hurt only by magic weapons. A weapon with a plus beats the same weapon without; a plain weapon can still
   beat a small magic one by its dice (a plain Two-Handed Sword d10 against a Dagger +1 d4+1) where magic isn't needed.
3. **Identify before selling.** Readying an item and comparing the stats shows who should have it; it is identified
   (a shop, 200 gp) before any sale.
4. **Wands, scrolls and potions are reserved for named fights** (the game's strategy file names the fight for each);
   charges left after their fight go to other hard fights, never to an easy one. **Use every consumable that wins
   a hard fight:** potions (Giant Strength on the best fighter where only blows count), wands, the Javelin of
   Lightning, the Necklace of Missiles; unused potions and an unread scroll went into Pool's finale (slot H).
   *Jeremy* + *seen* (Gold Box Guide 12, 2026-11-21 21:01; Guide 11's read of slot H)
5. **Restoration scrolls** are kept while a level drainer lies ahead (sold after the last one: Gold Box Guide 12),
   and are spent on the drain that can't be reloaded around.
6. **Movement 6 or better for everyone, always:** junk goes first; magic items stay unless rule 2 sells them.
7. **Cursed items** are marked and never readied outside a lab.
8. **Magic-user scrolls:** copy each spell the magic-users don't know into the spellbook first; we want every spell
   in the game. Then keep or reserve the scroll by rule 4.

- Unidentified magic items show without their plus in the item list: identify them before a hard fight (section 4).
  *seen* (Player 32)
- To read a clerical scroll: VIEW, ITEMS, READY it (both hands free: weapon and shield off), then USE, CAST, and pick
  the target. USE does nothing on a scroll that isn't readied. *seen* (Player 32, p32s1-s4)
- **A cleric can't READY a magic-user's scroll** (READY does nothing, no message): hand scrolls to a member of the
  scroll's class before a fight. *seen* (main chat 85, DOSBox, check 243)
- Clerics cast from cleric scrolls with no preparation; magic-users need Read Magic first. *book* (Manual) A scroll is
  held in both hands, so a fighter-mage puts the weapon away to read one in a fight. *seen* (Player 37)
- (Pool) **USE casts any scroll's spell** for a cleric or magic-user, with no level test (a level-1 magic-user can read
  a Fireball scroll). *code* (GAME.OVR 0x22AC4; Combat Chat 35) **A scroll's spell goes off at caster level 6, whoever
  reads it;** potions and other item spells (Speed, Giant Strength, Healing...) at level 12. So a low-level magic-user
  gets a level-6 buff or Fireball (6d6) from a scroll, a higher one no more. *seen* + *code* (Combat Chat 38, p37i1's
  spectres, draws 744-749; main chats 79-80, checks 179-187; START.EXE 0xBA:0x26C2) (Combat Chat 35's "at the reader's
  own level" was wrong.) **A wand's spell goes off at level 6 too:** a 1st-level magic-user's Wand of Lightning Bolt
  does 6d6 a bolt. *seen* (Combat Chat 38, the spell lab's wand_kob in DOSBox, three bolts)
- (Pool) A magic-user scroll found or bought unread can't be USEd (in a fight or in camp: USE does nothing, no message) until it has been read: cast READ MAGIC first (its effect lets the next USE read it); a cleric uses a cleric scroll unread. Ready the scroll before the fight, and read it in camp. *code* + *seen* (GAME.OVR 0x27466; DOSBox, Combat Chat 60, the spell matrix's scroll fixture).
- (Pool) A scroll with several spells opens on its **last** spell (the list in the scroll's slot order, under level headings): press the key for the one you want before CAST, or Enter casts the last; a cleric (or cleric multi-class) reads an unread clerical scroll at the USE itself, no Read Magic needed. *seen* (Combat Chat 61, DOSBox: scr3f_kob, cscr_kob)
- (Pool) **SCRIBE** (copying a magic-user scroll into the book):
  - copies only a spell of a level the magic-user already has slots for ("YOU CAN NOT SCRIBE THAT SPELL": a level-1
    magic-user can't copy Stinking Cloud). *code* (GAME.OVR 0x1838D; Combat Chat 35)
  - takes only a scroll already identified (read): Read Magic does it, and so does a shop's ID; an unread scroll lists
    nothing. *seen* (main chats 76-77, checks 159-168; Player 37)
  - costs rest time (4:15 for one 1st-level spell; Pool's nine spells took 11, 9 and 7.5 hours) and leaves the scroll's
    other spells on it; a one-spell scroll is used up. *seen* (main chat 76; Player 37, p37b2)
  - **one scroll a rest:** once a copy uses a scroll up, nothing more is copied until the next REST (the time offered
    still counts every marked spell), so plan one rest per scroll the marks will empty. *seen* + *code* (Player 37's
    p37b2, three rests for nine spells on five scrolls; Combat Chat 38, GAME.OVR 0x247B3)
- **A potion is drunk only from a free hand:** USE does nothing until it is READIED, and with weapon and shield readied
  READY refuses it, with no message: unready the shield first. USE then drinks it without a message. (Pool) Healing
  heals 2d4+2; Giant Strength gives STR 21/00 for (d4 x 10) + 40 minutes; Neutralize Poison drunk by a member who
  isn't poisoned heals 1d4+8. *seen* (main chats 73, 77, 80; checks 137, 164-168, 188)
- (Pool) **Combat items:** a Javelin of Lightning (USE in a fight) hits the aimed figure for 1d6+20 and the next figures
  on the line beyond it (3 squares' worth) for a flat 20 each, a save halving each: aim so the line runs on through the
  crowd. *seen* (Combat Chat 39, the spell lab's jav_kob in DOSBox: 24, 20, 20) A Potion of Speed works at once (the
  drinker struck twice); the Necklace of Missiles' fireball goes off at once on the aimed square and catches your own
  beside it: aim it as a Fireball. *seen* (Gold Box Player 45, p45c1)
- (Pool) **Cloak of Displacement:** the first attack roll above 1 against its wearer in each fight misses, once a
  fight; the rest of the fight it does nothing. *code* (effect 0x59, GAME.OVR 0x110EB; Combat Chat 35) + *seen* (on
  Tyranthraxus, Player 6's draw 860)
- (Pool) **Rings of Protection:** two can be worn but only the better plus counts for AC, and magic body armour (+1 or
  better) cancels a ring's AC (its saving-throw plus still counts). *code* (START.EXE 0xE22; Combat Chat 36)
- Only a readied mirror turns a basilisk's gaze back, and it needs a free hand: READY refuses it when the hands are full.
  *code* (GAME.OVR 0x10908) + *seen* (Player 17)

**Undead**
- **Some undead need a magic weapon and some don't;** skeletons and zombies, for example, fall to plain weapons.
  *Jeremy* Where they do need one, give every front-liner a magic weapon before the fight, trading them round the party.
  In Pool, wights need one: a plain mace left a wight untouched for five rounds. *seen* (Player 32, p32b8)
- (Pool) **Which undead need what:** wights are hurt only by magic or silver weapons; wraiths take full damage from
  magic weapons, half from silver, none from others; a mummy takes half damage from magic weapons; monsters flagged
  0x77 are hurt only by magic weapons. Any plus counts: no "+2 or better" rule appears in the code. *code* (Combat Chat
  34; special_affects.gd, GAME.OVR category 5) Later games: **unconfirmed** (request to Combat).
- (Pools) **Crossing a Pool of Darkness** between the Realms and an outer dimension destroys most magic items: store
  them with Elminster in Limbo first. Players: elemental-resistance rings, the vorpal sword and every non-magic item
  survive; carry a fine long bow and plain arrows. *book* (Pools Manual p.10) + *players* (strategy/pools-of-darkness.md section 4)

## 3. Spells

**Memorizing**
- Fill every spell level before a hard fight, not just level 1: a party that fought with its level-2 and level-3 slots
  empty lost fights it could have won. *seen* (Player 27, Stojanow report)
- Camp and memorize before each event: a party that reached a 30-figure fight with its Sleep spells used up lost.
  *seen* (Player 15, p15c1/p15c2)
- Rest time to memorize: 4 hours plus 15 minutes for each spell, counted for the member with the most to learn. *seen*
  (Player 15) (The manual says 15 minutes per spell level: plan by the *seen* figure.) An interrupted rest keeps only
  the spells already finished, in the order picked. *book* (Manual)
- Keep one Slow Poison memorized in the party, in a cleric's first free level-2 slot. *code* (Player 27)
- The magic-user's LEARN page and camp CAST's spell list open on the *last* spell; End wraps to the first. Check which
  spell is lit before choosing. *seen* (Player 3; main chat 65, check 102)
- Spells cast in camp last into the next fight while their time runs (Bless, Prayer, Protection from Evil). *seen*
  (Player 33, p33c3) At low level that is minutes (section 4's buffs).
- **Rest before you break camp:** spells picked under MEMORIZE are learnt only by resting in that same camp; leave camp
  (or save and load) first and the picks are gone. *seen* (main chat 83, checks 218-224)
- Two Blesses (or two of any spell) on one member are two records. *seen* (main chat 83)

**What the game gives the casters** (Pool; *code*: START.EXE class tables, read 2026-11-20)

**A spell's level needs a caster level** (*Jeremy*, 2026-11-20, Gold Box Guide 2; *code*: the slot tables below)

| Spell level | Cleric level | Magic-user level | Examples |
|---|---|---|---|
| 1st | 1 | 1 | Bless, Cure Light Wounds; Sleep, Magic Missile, Shield |
| 2nd | 3 | 3 | Hold Person (cleric), Spiritual Hammer; Stinking Cloud, Mirror Image |
| 3rd | 5 | 5 | Prayer, Dispel Magic; Fireball, Lightning Bolt, Haste, Slow, Hold Person (magic-user) |
| 4th+ | 7 | 7 | beyond Pool's caps (cleric 6, magic-user 6): Curse of the Azure Bonds on |

(Silver Blades) Higher spell levels: cleric 6th at level 11 (only with Wisdom 17+); magic-user 6th at 12 (Intelligence
12+) and 7th at 14 (Intelligence 14+); rangers' druid 2nd at 12. *book* (Silver Blades Journal pp.55-57)

(Pools) Cleric 7th at 16 (Wisdom 18+); magic-user 8th at 16 (Intelligence 16+) and 9th at 18 (Intelligence 18+);
rangers' druid 3rd at 16. Spell preparation: 4 hours (levels 1-2), 6 (3-4), 8 (5-6), 10 (7-8), 12 (9), plus 15 minutes a
spell level. *book* (Pools Journal pp.9, 55-58)

A multi-class casts by its level in that class: a fighter 5 / magic-user 4 has second-level spells, not Fireball.
(Pool) A scroll's spell above the magic-user's level can be cast from the scroll (at level 6) but not copied into the
book (section 2). *code* + *seen* (Combat Chats 35, 38)

| Level | Cleric (before Wisdom) | Cleric, Wisdom 17-18 | Magic-user |
|---|---|---|---|
| 1 | 1 | 3 | 1 |
| 2 | 2 | 4 | 2 |
| 3 | 2/1 | 4/3 | 2/1 |
| 4 | 3/2 | 5/4 | 3/2 |
| 5 | 3/3/1 | 5/5/2 | 4/2/1 |
| 6 (cap) | 3/3/2 | 5/5/3 | 4/2/2 |

- (Pool) **Wisdom's bonus spells hold at every level:** 13 and 14 each add a first-level spell, 15 and 16 each a
  second-level, 17 a third-level, each once the cleric has that level's spells; Wisdom 18 adds no more than 17. The
  original's own records: CEDRIC (WIS 18) at levels 1-6 has 3, 4, 4/3, 5/4, 5/5/2, 5/5/3; DIRTEN (WIS 16) at 4-6 has
  5/4, 5/5/1, 5/5/2. *seen* (main chat 71: record bytes 0xB2-0xB4 in the Player lab's saves) + *code* (our engine,
  party_member.gd) Intelligence adds no spells.
- Clerics know every cleric spell. A magic-user's book starts with 4 first-level spells and gains one a level, plus
  what is copied from scrolls, so its picks matter. *book* (Manual)

**Casting in a fight**
- **Some spells go off at once; the rest go off at the caster's next turn, aimed then, and a hit in between spoils
  them.** *Jeremy* + *code* (START.EXE spell table, byte 12)
  - At once: every first-level magic-user spell but Read Magic, every second-level magic-user spell, Blink, Detect
    Magic, Slow Poison.
  - Next turn: every other cleric spell (Cure Light Wounds, Bless, Hold Person, Prayer...) and the third-level
    magic-user spells (Fireball, Lightning Bolt, Haste, Slow, Hold Person...). Cast these before the lines meet: Hold
    Person and Prayer begun in melee never went off. *seen* (Player 30, p30d1/d3/e1)
  - The rule: a spell whose casting time (byte 12) is 3 or more rounds' worth BEGINS CASTING and goes off at the
    caster's next turn; under 3 it goes off at once. Bless (10) and Cure Blindness (10) wait; Hold Person (5) waits
    one. *code* (Combat Chat 34; GAME.OVR 0x14C0F)
- A caster wounded before a begun spell goes off LOSES A SPELL but keeps it in memory. *seen* (Combat Chat 33) + *code*
  (Combat Chat 34) (Pool's original takes the copy from the attacker's memory instead, if it has one: START.EXE
  0xBA:0x148B.) It loses the spell but not the turn: at its next turn it still has its full movement and attacks, so a
  spoiled cleric can still walk up and fight. *seen* (Combat Chat 37, Player 35's p35i6; GAME.OVR 0x14CFE)
- A caster hit recently can't choose CAST: guard casters with fighters. *book* (Manual)
- **Casters in melee:** stepping back gives a free blow, so casters don't step back; magic-users stay out of melee;
  clerics may begin spells in melee, a calculated risk (a hit before it goes off spoils it; keep their AC good), or cast
  an at-once spell. *Jeremy* (Gold Box Guide 12, 2026-11-21 20:29-20:38; corrected 2026-11-22: Gold Box Guide 9's "a
  caster in contact steps back before casting")
- **Aim by MANUAL, straight to the cell wanted**, not by NEXT/PREV scans; for area spells pick the cell so no ally is
  inside and so a second cloud sits beside the first, not on it (two Stinking Clouds side by side cover 8 cells,
  overlapped only 6). *Jeremy* (Gold Box Guide 9, p41g1's video)
- In a fight's CAST list Home moves the highlight up and End down; it opens on the last spell, and long lists page with
  NEXT. EXIT from a spell's aim asks ABORT SPELL? *seen* (Player 30)
- Magic resistance is rolled for each target after its save; a creature's spell can catch the creature itself. *code*
  (GAME.OVR 0x115BF; Player 6)
- In an anti-magic area, CAST does nothing, even in camp: heal there by resting. *seen* (Player 25; Pool's place is in
  poolrad.md)

**Computer-run casters (QUICK)**
- **QUICK members cast only with MAGIC ON: press Alt-M in every fight,** because the game turns it off at each fight's
  start. *code* (GAME.OVR 0xE457) + *seen* (Player 15)
- QUICK casters often swing instead of casting: they never cast Prayer or Stinking Cloud in three tries, and the clerics
  left Bless unused. **Cast key spells by hand.** *seen* (Stojanow report)
- The computer never aims an area spell where it would catch its own side, so once the lines meet QUICK casters seldom
  cast Sleep, Stinking Cloud or Fireball. *book* (Manual, Cluebook) + *seen* (Combat Chat 33)
- QUICK still throws Hold Person and Sleep at monsters they can't affect (ettins). *seen* (Player 27, p27a1)
- QUICK suits weak hordes, not boss fights; QUICK members always use readied magic items and shoot readied bows when no
  enemy is adjacent. *book* (Manual, Cluebook)
- A member on QUICK chooses his own weapon each turn and may put a magic one away for another weapon (with no enemy next
  to him, a missile weapon rates higher): a Two-Handed Sword +1 (+3 vs Undead) put away loses its undead bonus until
  READYed again, so keep fighters with such a weapon off QUICK against undead, or re-READY after the fight. *seen*
  (Combat Chat 40, Player 37's p37i1, BRAM on QUICK at the spectres: his effect 3 gone; GAME.OVR 0x11B35)
- The computer's choice: each turn it tries spells by priority: 7 Sleep, Stinking Cloud, the cleric's Hold Person,
  Fireball, Lightning Bolt; 6 Magic Missile, Charm Person, the magic-user's Hold Person, Prayer; 5 Slow, the cleric's
  Dispel Magic; down to 1 Protection from Evil. *code* (START.EXE spell table byte 13; Combat Chat 33)
- A pure magic-user run by the computer (an enemy mage, or a member on QUICK) never walks towards a foe: with nothing
  to cast or use in range it stands on guard, so a lone enemy mage stays where the fight put him. *code* + *seen*
  (Combat Chat 38, GAME.OVR 0xB44E; Player 36's p36e1, YARASH in 7:23 stood all fight twice)

**Prefer restraint to damage**
- One blow kills a sleeping or held enemy, so Sleep, Hold Person and Stinking Cloud usually beat damage spells. *book*
  (Cluebook)
- **Among the cleric spells, healing comes first.** A member knocked out loses the fight's experience (section 6), and
  too big an experience gap between members can sink a run. *Jeremy*

**The spells** (Pool; *seen* in Combat's spell lab, Combat Chats 33-34, unless marked; "level" is the caster's level in
the spell's class)

- **Sleep** (magic-user 1; at once; no save). *Jeremy:* the spell to cut the enemy down at low levels; it can take out
  the Slums' ogres. It sleeps 4d4 hit dice of creatures (about 10 a cast; kobolds and orcs cost 1 each), so everything in
  the 3x3 sleeps, **the caster too**: aim it two squares off (a lone caster aiming at the next square put the party to
  sleep and it was destroyed). Not big monsters (ettins) or a level-6 magic-user (*seen*, Stojanow); short range (*book*).
  An ogre goes down now and then, a troll or a spectre never: on the Slums' ogres and trolls (2:20 0,14), 10 casts
  (4d4 = 7-13) put 2 ogres to sleep and no troll. *seen* (Combat Chat 34; each fight matched ours draw for draw)
- **Stinking Cloud** (magic-user 2; at once; range 3). *Jeremy:* very good for taking out casters and making fights
  easier.
  - **The cloud is 2x2:** the aimed square and the squares right, below and below-right. With enemies to your right or
    below, aim one square past the nearest so you stay outside.
  - A **failed** save vs poison: helpless d4+1 rounds, its turn lost at once. A **made** save only "starts to cough":
    for a round no spell or item and AC 2 worse, but **not helpless**, whatever the manual says. *code* (GAME.OVR
    0xF6C0) + *Jeremy*
  - **The cloud stays for the caster's level in rounds**; anyone in it saves again each round. **The computer never
    walks into it**, so a cloud across a corridor holds monsters back. *seen* (Combat Chat 34)
  - Kobolds resist 25% of the time; orcs need about 13-16. Bunched ettins in a cloud died to single blows. *seen*
    (Player 30, p30d2)
  - On ogres and trolls it works about half the time (23 saves, 13 failed, 10 made); spectres ignore it. *seen*
    (Combat Chat 34, the spell lab on 2:20 0,14) Spectres and wights (anything with effect 0x6F) are never affected;
    ghouls are. A coughing figure still fights: strike the ones that "CHOKE AND GAG FROM NAUSEA" first. *seen* + *code*
    (Combat Chat 49: DOSBox sctr5, GAME.OVR 0x2B9D1)
- **Hold Person** (cleric 2, next turn, 3 picks; magic-user 3, next turn, 4 picks; save vs spell; man-sized only).
  *Jeremy:* great for taking out annoying enemies with poorer saves. The cleric's lasts 4 + 1/level rounds, the
  magic-user's 2/level. A held figure is slain by any blow and loses its guard and any spell it was casting. Use it on
  enemy casters (they are persons). **By hand:** after each TARGET the aim starts again on the caster, so press NEXT to
  the next figure; a figure picked twice costs no pick; EXIT uses up a pick; when the picks run out the spell goes off
  on those taken. *seen* (Combat Chat 34) It never held trolls (7 casts) or spectres (8): they aren't persons. *seen*
  (Combat Chat 34) **Three different figures:** TARGET three and the aim closes by itself; TARGET on a figure already
  picked keeps the aim up and adds nothing, so among look-alikes (twelve 8TH LVL FIGHTERs) count your NEXTs from the
  caster to know whom you picked. *seen* (Player 41, p41x2 at 5:7's guards)
- **Magic Missile** (magic-user 1; at once). *Jeremy:* the first-level spell once Sleep no longer serves. Never misses
  (no roll, no save), ignores most resistances (good on undead), interrupts enemy casting; Shield cancels it. *book*
  **In the original Pool a level-1 magic-user's does nothing** (level / 2 missiles, rounded down: *code*, GAME.OVR
  0x28451; an original bug: ours fixes it unless SETTINGS ORIGINAL'S BUGS is on). Enemy mages' Magic Missiles finish
  wounded members: kill the mages first. *seen* (Stojanow report)
- **Charm Person** (magic-user 1; at once). *Jeremy:* can turn the tide in some battles. **A charmed monster fights to
  the end:** its morale is set to 100, so it never runs or surrenders, and it hits with the party's difficulty bonus;
  Bless (+5) and Curse (-5) also shift a computer-run figure's morale test. *code* (GAME.OVR 0xF05B, 0xED68, 0x2BBEF;
  Combat Chat 43, the spell matrix's chk1)
- **Fireball** (magic-user 3; next turn). *Jeremy:* loosens up large groups, best on many low-HP enemies. The caster's
  level in d6, half on a save; 7x7 indoors (radius 3), radius 2 outdoors; a caster aiming within 3 squares burns
  himself. **It reaches about 3 squares from its aim** (a circle: dx² + dy² <= 10), so aim it with every ally 4 or more
  squares off: LIRA's at a guard two squares from our front row did 15 to ARN and 15 to BRAM. Where allies are that
  close, use Stinking Cloud or Hold Person. *seen* (p41g1's video, Gold Box Guide 9; Player 42's read of the p41g1
  replay)
- **Lightning Bolt** (magic-user 3; next turn). *Jeremy:* great if you can get it bouncing round right; it depends on the
  map. It bounces off walls: mind your own party. *book* From the aim square it runs 8 squares' worth (a diagonal step
  costs 1.5); each wall turns it back along its line, and the first bounce costs 4 squares more when the caster stands
  within 4 squares of that wall; every figure on its path (party and caster too) saves for half. **Aim it along a long
  open line, not at a near wall with friends or the caster between.** *seen* + *code* (Combat Chat 36: BAKSHI,
  magic-user 4, hit by his own bolt in the kobold caves; GAME.OVR 0x29973)
- **Slow** (magic-user 3; next turn; no save). *Jeremy:* useful against enemies with several attacks. As many figures
  as the caster's level, nearest the aim point first; 3 + 1/level rounds; halves movement and attacks (a one-attack
  monster strikes every other round); on a hasted figure it only ends the Haste.
- **Haste** (magic-user 3; next turn). *Jeremy:* turns your fighters into killing machines. The caster's level in
  allies; 3 + 1/level rounds; doubles movement and attacks; each target ages a year; on a slowed figure it only ends the
  Slow. A hasted caster still casts one spell a turn (a cast ends the turn): Haste the fighters. *code* (Gold Box Guide 2)
  **Don't recast it on a hasted member:** with the old one's time all left it adds a record and nothing else; with less
  left, the old one goes and the member ages another year. *seen* (main chat 84, checks 235-238) (Pool) Cast in camp
  it reaches the first members in party order (as many as the caster's level): put the fighters first (poolrad.md
  section 4). Cast in the middle of a round, it doubles a QUICK or computer-run figure's blows at its next turn if it
  hasn't struck yet that round. *code* (Combat Chat 44, GAME.OVR 0xC3C7 -> 0x1351E)
- **Friends** (magic-user 1; camp): +2d4 Charisma (at most 25) for 1 minute a level: cast it just before a talk. A
  second Friends of equal length raises Charisma again; a longer one gives back the first one's starting Charisma.
  *seen* (main chats 81, 83)
- **Bless** (cleric 1; next turn, a long delay). *Jeremy:* can be used well, but he rarely does: try it. +1 to hit for 6
  rounds, only for members not yet in melee. *book* + *seen*
- **Prayer** (cleric 3; next turn). Within 6 squares of the caster, the party +1 to hit and on saves and enemies -1, 1
  round a level: cast it from the middle of the line, not the back. *code* (GAME.OVR 0x2B04A) + *seen* (p29d1)
- **Protection from Evil** (cleric 1, next turn; magic-user 1, at once). +2 on saves against evil attackers (its -2 to
  be hit is overwritten before the roll); it **doesn't stop level drain**. *book* + *code* (Combat Chat 32, GAME.OVR
  0x10FFF)
- **Enlarge** (magic-user 1; at once; camp or fight) on a fighter, before or during a fight. *Jeremy* + *code* (spell
  table) **Strength** (magic-user 2) is camp only. *code*
- **Silence 15'** stops enemy casters. *book* **Slow Poison** keeps a poisoned member alive until a temple (section 6).
  *book*
- **Animate Dead** (cleric 3; a fight spell). Each dead figure (not already undead) in its area, up to a number set by
  the spell's power, gets up on the caster's side ("is animated") at full hit points, as undead (TURN works on it),
  with no memorized spells, movement 6, attack level 0; brought to 0 again it dies for good. Works on monsters and on
  fallen members alike. Not yet in ours (docs/coverage.md, spell 36). *code* (main chat 71: GAME.OVR 0x29087,
  0x2C753) Cast in camp it raises the first dead members in party order, up to the caster's level; elves and
  half-elves rise too. *seen* (main chat 84, checks 235-238)

The rest of Pool's list, with suggested uses (Jeremy, 2026-11-20: "a good starting point"; to be tried in play or the
arena):
- Cleric: **Cure Light Wounds** (the healing priority); **Detect Magic** (at once; which loot is magic: part of the
  audit); **Resist Fire** / **Resist Cold** (before a known fire or cold fight: fire giants, breath, enemy Fireballs; the
  cluebook suggests Resist Fire for the finale); **Spiritual Hammer** (a magic weapon for the cleric, for enemies plain
  weapons can't hurt); **Dispel Magic** (ends enemy effects, frees our held or charmed); **Find Traps** (camp);
  **Cure Blindness**, **Cure Disease** (camp only), **Remove Curse** (save the temple's 1000, 1000, 3500); **Snake
  Charm** (snakes only); **Curse**, **Cause Light Wounds**, **Cause Blindness**, **Cause Disease**, **Bestow Curse**,
  **Protection from Good** (rarely worth a slot); **Animate Dead** (above: raises the fallen, enemies or ours, to fight for the party);
  **Restoration** is in the table at cleric level 7, beyond Pool's cap: scrolls only.
- Magic-user: **Shield** (at once; stops Magic Missile, better AC: for a mage facing mages); **Mirror Image** (at once;
  keeps the mage alive against enemy spells; (Pool) **not against blows**: an image takes only a spell aimed at its owner,
  never a weapon or a touch, unlike the tabletop rule: the original's bug #14 (docs/original-bugs.md; fixed in ours unless
  ORIGINAL'S BUGS is on) *code* (GAME.OVR 0xF61B) + *seen* (2:9's two magic-users, Combat
  Chats 6-7, matched to the fight's end); so no help against drainers); **Ray of Enfeeblement** (cuts a big melee enemy's damage: ogres, giants); **Read Magic** (camp;
  for scrolls); **Knock** (camp; locks); **Friends** (camp; Charisma for a parley); **Protection from Normal Missiles**
  (archer-heavy fights); **Protection from Evil 10'** (the party version); **Blink**, **Invisibility**,
  **Invisibility 10'**, **Detect Invisibility**, **Reduce**, **Burning Hands**, **Shocking Grasp** (touch spells: poor
  for a mage who stays out of melee); **Dispel Magic**.

**Turning undead**
- **TURN every time undead appear, once per cleric per fight, in round 1, before casting or fighting.** *Jeremy*
  TURN with no undead on the field says NOTHING HAPPENS and spends the cleric's TURN for the fight. A level-5 cleric
  turned both of 4:10's spectres. *seen* (Combat Chat 34)
- **Turned undead run** on every one of their turns ("IS FORCED TO FLEE") and never surrender; one cornered at the
  field's edge stands and guards, and a member next to it gets a free blow when it moves off. Finish them before they
  get away: they give no experience if they do. *code* + *seen* (Combat Chat 49: GAME.OVR 0xBCC1, DOSBox tu_spec5)
- QUICK clerics (and paladins from level 3) turn by themselves once a fight, at their first turn with undead in sight,
  so taking control of one after its first turn leaves no TURN on the menu. *code* (GAME.OVR 0xADC3) + *seen* (the
  graveyard, Combat Chat 5; Combat Chat 34)
- The lowest cleric level that can turn: wights 1, wraiths 3, mummies 4, spectres 5, vampires 6; a level-6 cleric
  destroys skeletons and zombies outright. *book* (Journal, Cluebook)
- (Pool) The d20 needed: a wight 20 / 19 / 16 / 10 / 7 / 4 at cleric levels 1-6; a spectre can't be turned below level
  5, then 20 / 16 / 13 / 10 at 5-8: against spectres, fight with magic weapons. *code* (Combat Chat 32)

**Example spell lists (party A; Jeremy, 2026-11-20: a starting point)**

Clerics (Wisdom 17-18; CLW = Cure Light Wounds, PfE = Protection from Evil; levels 1 / 2 / 3 split by "/"):

| Level | Healer (human cleric 1) | Battle cleric (human cleric 2) |
|---|---|---|
| 1 | CLW x2, PfE | CLW x2, PfE |
| 2 | CLW x3, PfE | CLW x2, PfE x2 |
| 3 | CLW x3, PfE / Hold x1, Slow Poison, Spiritual Hammer | CLW x3, PfE / Hold x3 |
| 4 | CLW x4, PfE / Hold x2, Slow Poison, Sp. Hammer | CLW x3, PfE x2 / Hold x3, Sp. Hammer |
| 5 | CLW x4, PfE / Hold x2, Slow Poison, Sp. Hammer, Resist Fire* / Prayer, Dispel Magic | CLW x3, PfE x2 / Hold x3, Sp. Hammer x2 / Prayer x2 |
| 6 | as 5 / as 5 / Prayer, Dispel Magic, Cure Blindness* | as 5 / as 5 / Prayer x2, Dispel Magic |

\* swapped in for known fights (Resist Fire: fire giants, the finale; Cure Blindness and Cure Disease after the mummies).
Bless, if wanted, takes a PfE slot.

Human magic-user: book Sleep, Magic Missile, Shield, Charm Person; then Stinking Cloud (3), Mirror Image (4), Fireball
(5), Lightning Bolt (6).

| Level | Memorized |
|---|---|
| 1 | Sleep |
| 2 | Sleep x2 |
| 3 | Sleep x2 / Stinking Cloud |
| 4 | Sleep, Magic Missile, Charm / Stinking Cloud x2 |
| 5 | MM x2, Sleep, Charm / Stinking Cloud x2 / Fireball |
| 6 | MM x2, Charm, Shield / Stinking Cloud, Mirror Image / Fireball, Lightning Bolt |

Elf fighter/magic-user (its magic-user level trails): book Sleep, Enlarge, Charm Person, Magic Missile; then Stinking
Cloud (3), Ray of Enfeeblement (4), Haste (5), Slow (6).

| Level | Memorized |
|---|---|
| 1 | Sleep |
| 2 | Sleep, Enlarge |
| 3 | Sleep, Charm / Stinking Cloud |
| 4 | Sleep, Enlarge, Charm / Stinking Cloud, Ray of Enfeeblement |
| 5 | Charm, Enlarge, MM, Shield / Stinking Cloud x2 / Haste |
| 6 | as 5 / as 5 / Haste, Slow |

Scrolls (Kovel, Bane's temple) add Hold Person, Haste, Slow and Fireball copies: adjust the books when they're found.
- Read Magic, Friends, Find Traps, Knock, Strength and Cure Disease are camp-only: chosen in a fight they say CAMP ONLY SPELL and nothing happens (the turn is kept). Cast Read Magic in camp and USE the unread scroll there: its effect lasts a minute, so it is gone by the time a fight a step away reaches the caster's turn. *seen* (Combat Chat 62, DOSBox rm_kob)

## 4. Before a fight

**The party audit: before every hard fight** (*Jeremy*, 2026-11-20; ai-business-ideas ideas/game-modernizer.md). A hard
fight: a scripted battle, a boss, a known killer, or anything the game's strategy file flags.

1. **Levels:** the party is at the level this stretch needs (the method below; poolrad.md gives Pool's), and everyone
   who qualifies has trained.
2. **Gear:** each member's best weapon and armour readied; fighters in the AC set or the damage set, whichever this
   fight needs (section 2).
3. **Magic weapons:** where the enemy needs them (some undead), every front-liner has one, traded round the party.
4. **Spells:** every slot at every level full, with spells that suit this fight (Resist Fire for fire, Slow for
   multi-attackers...).
5. **Items:** magic items identified and readied; wands and potions with the members who will use them.
6. **Weight:** junk sold; movement 6 or better for everyone (section 2).
7. **Health:** everyone at full HP; no poison, disease or drain left untreated.
8. **A save** just before the trigger, so that a loss costs minutes, not an hour. *Jeremy* + *book* (Curse reference
   card: "go back to your last saved game")

**The audit table** (*Jeremy*, 2026-11-20, Gold Box Guide 2): printed before every hard fight (the Player's tool at each
checkpoint before one), one row per member: levels; experience per class and the total earned (per class x classes);
**levels owed now**; the next level and the experience still to earn for it; HP; AC; THAC0; movement; magic items
carried but not readied. Then the party's totals: HP, the disablers (Sleeps; Hold Person casts and picks; Stinking
Clouds), cures, Restoration scrolls, the reserved items for this fight, and the members at AC 0 or better. **Flags:**
any level owed; a level within 500 experience of a member (a short detour may be worth it); gear not readied; anyone
below movement 6; undead ahead without magic weapons for the fighters or Restoration scrolls in the packs. Example:
docs/strategy/stuck-fights.md (Sokal Keep: DORN owed fighter 2, ELWEN and LIRA within 354 and 170 of a level;
Stojanow: LIRA 452 from magic-user 5, i.e. Fireball).

**The loadout review: before each stretch and each hard fight** (*Jeremy*, Gold Box Guide 9, 2026-11-21 14:54; Gold Box
Guide 12, 20:56-21:05): each member's spells chosen for the fights ahead, not the default fill (otherwise the example
lists in section 3 stand); each scroll, potion and wand with the member who uses it and the round it is used; what to
sell or leave. **Think long term: spend nothing a later fight needs.** For the finale's twelve guards: as many Hold
Persons as the slots allow (Pool's whole loadout: poolrad.md section 3; docs/strategy/player-capability.md section 3).
**Written at the inn, checked again at the fight's door** against that day's ledger (the trip's loot can drop movement
to 3: the throne room, `s44door`); every consumable gets a user, a later fight or a sale; before the last fight
everything may be spent, but never by a worse tactical choice. *Jeremy* (Gold Box Guide 13, 2026-11-22 09:00)

**A failed audit** means fixing it first: earn levels on mop-up fights and train, then plan the tactics by hand. Cheats
(save edits, auto-level, teleports) are a last resort. *Jeremy*

**Is the party's level right?** (the method; *Jeremy*, 2026-11-20) Three signals, cheapest first:
1. **Players' reports:** the levels human players had when they took the stretch (*players*, with links, in the game's
   strategy file).
2. **A fight rating from the game's data:** for each hard fight, the expected rounds the party needs to kill the enemy
   against the expected rounds the enemy needs to drop the party, at the party's real stats. Well above 1: ready; below
   1: earn levels first. (To be built after Stage 1; board request.)
3. **Results:** under the audit, two losses in three tries means under-levelled.

**Train as soon as anyone qualifies.** If the funds are short, go and get them (treasure, mop-up fights), then come
back. *Jeremy* Training cuts experience to "the level after next, less 1", so experience above that is lost: a
multi-class left long untrained lost experience, and one party carried four untrained levels into the graveyard's
spectres. *seen* (Player 3; Player 33) (Pool) **The levels decide it:** the Slums' trolls (2:20 0,14) beat six tries at
F2/F2/C2-3/C2-3/MU2-3 and fell to the seventh at F3/F3/C4/C4/MU3/MU3; training money had run out, and Kuto's Well
(Norris) paid for the levels: clear it and train before the trolls. *Jeremy* (his play 2026-11-22)

**Buffs: long ones in camp, short ones at the pivotal moment** (*Jeremy* + *code*: START.EXE spell table, bytes 4-5; a
round is a minute; "a level" is the caster's level)
- In camp just before the trigger, the long buffs: Strength (60 rounds a level), Enlarge, Resist Fire, Resist Cold,
  Protection from Normal Missiles (10 a level), Shield (5 a level), Protection from Evil (cleric 3 a level; magic-user
  and the 10' radius version 2 a level), Mirror Image (2 a level). Spells cast in camp carry into the fight while their
  time runs. *seen* (Player 33, p33c3) **At low level they last minutes:** a 1st-level cleric's Protection from Evil 3
  minutes, a 1st-level magic-user's Shield 5 and Enlarge 10, and a 10-minute REST ends them: cast them right before
  the fight, not at the last camp. Enlarge on a member already at 18/00 raises nothing. *seen* (main chat 78, checks
  173-175)
- In the fight, at the pivotal moment (the turn before the lines meet, the round the boss closes): Bless (6 rounds),
  Prayer (1 a level), Haste (3 + 1 a level), Spiritual Hammer (1 a level).
- The cluebook and Curse's card say to cast everything (Bless, Prayer, Protection from Evil, Enlarge, Invisibility 10',
  Haste) in camp on the square before the trigger, then step in. *book* The durations above say which of those last.

**Before any fight**
- **Press Alt-M (MAGIC ON)** at the start of every fight if anyone is on QUICK (section 3). *code* + *seen*
- **Marching order:** four in front to protect the back, one shooting from the back, the magic-user held in reserve
  (section 5). *Jeremy* Archers in the back: a missile can't be fired with an enemy adjacent. *book* (Manual) **The
  marching order is the fight's front row:** the order's first four start in contact when a fight opens on the party
  (5:7's guards); put the casters after the fighters with camp ALTER, ORDER before a known fight. *seen* (Player 40,
  p40e0)
- **Judge back-to-back fights together:** a fight that follows another with no camp between is fought with the first
  fight's damage and without its loot readied. *seen* (Player 29, p29b2: Tyranthraxus after his guards)
- **Where a fight starts can be chosen:** an event often lies on several squares (a row of a room), and the battlefield
  is built around the square the party stands on (13 x 5 map squares); a square beside a wall closes that flank, and
  with a distance-0 wave (monsters anchored on the party's square) it decides where the enemy starts. Check the area map
  for the event's squares before a hard fight. *code* (Gold Box Guide 8: the kobold throne, 8:13 4,3 / 5,3 / 6,3)

**The game isn't a straight line.** Knock out what you can, move forward, and come back to what's too hard. *Jeremy*
Answering LEAVE puts some fights off to be taken later at a higher level. *seen* (Players 15, 23) Skip fights not
worth the time: (Pool) at Podol Plaza (1:18) DISGUISE, not STRIDE BOLDLY: its orc bands are 15 rounds for about 180
experience each. *Jeremy* (2026-11-22 18:14, after trying it)
- A healing potion held for a hit-point mark (drink at 20 HP or less) never fires against a breath that takes a member from full to 0 in one blow: drink before the breath fight or not at all. *seen* (Gold Box Player 48, p48t3/p48t5: ARN, BRAM, CEDRIC fell to Tyranthraxus with their potions unspent)
- **Reload is a tactic, not a failure** (*Jeremy*, 2026-11-26 19:48: "Loading the game is a real part of the strategy because it saves a lot of time"): quick-save at the door; reload at once when the round's order is wrong, the key opening fails (a TURN, a disabler, the first area spell), or anything lasting happens (a drain, disease, a charm, a death). In Valhingen Graveyard about half his ~50 reloads came before any member acted; the three mummies took 23 tries in about ten minutes and were then won with 0 HP lost. *Jeremy* (his play 2026-11-26)

## 5. In a fight

**The line**
- **Four in front to protect the back; one shooting from the back; the magic-user held in reserve.** *Jeremy*
- **Fighters GUARD only when no enemy can be reached;** otherwise they move toward the enemy and form a line of four, or
  three with the fourth covering the corner. *Jeremy* (Gold Box Guide 2, 2026-11-20 13:19) **A fighter with an enemy in
  reach attacks it, never GUARDs,** above all while a caster beside him is being hit (p39c2's video 44:00-45:30: BRAM
  guarded at 35 HP while two trolls took ELWEN from 30 to 4). *seen* + *Jeremy* (Gold Box Guide 10, 2026-11-21 15:46)
- **No cleric in reach of an enemy with three attacks** until it is held, asleep or down: a cleric who stepped up to
  strike the Slums' contact troll lost 14-20 HP in one turn. **No caster steps forward to cast** when that ends in reach
  of an awake enemy (SHAZAM stepped from 31,14 to 29,11 to Sleep at Podol Plaza and fell to the orc leaders). *Jeremy*
  (his play 2026-11-22)
- Outnumbered: hold a short line at a doorway or corridor, focus on one target at a time, keep a reserve to fill gaps.
  Spread out against breath weapons and area spells. *book* (Cluebook)
- Keep archers and dart-throwers out of reach: a missile can't be fired with an enemy adjacent. *book* (Manual)

**Never give the enemy free attacks** (*Jeremy*)
- Stepping away from or past an adjacent enemy gives it a free blow at your back: never walk weak or wounded members
  past enemies. *book* (Manual)
- The enemy gets that blow only if its turn this round is still to come, or it hasn't struck yet, or you step past its
  front: step away just after it has acted. *code* (GAME.OVR 0x132F8; Combat Chat 34)

**Attacking**
- **Gang up:** the first two attackers strike a defender's front; the third and later strike its rear, at a much worse
  AC. Put three or four on the dangerous enemy. *book* (Manual)
- **Disablers go on the enemies in contact first** (Hold Person, Stinking Cloud), then the casters, then the far ones:
  holds on far guards while the ones in contact hit us lost fights (p42f6). *Jeremy* (Gold Box Guide 12, 2026-11-21
  20:38) **Then the casters:** enemy mages' Magic Missiles finish wounded members; Hold Person or Stinking Cloud them
  (section 3). *seen* (Stojanow report) (corrected 2026-11-22: "kill the casters first" now comes after those in
  contact, Gold Box Guide 12)
- **Which line first depends on which is more dangerous** (*Jeremy*, 2026-11-23 07:33: "Both can be true under
  different circumstances. It depends on how dangerous the enemy front line is or how dangerous the back line is"; he
  says watching him play teaches it better than a rule). The contact-first rule above is the default; when the back
  line is the bigger danger, these two come first:
  - Sleep in round 1 on the 3x3 with the most sleepable enemies, even far back, not the nearest: in Jeremy's opening,
    fights where Sleep landed in round 1-2 had bigger bands and cost less (5.1 HP against 7.6), e.g. 15 of 30 orcs
    asleep from two round-1 casts. *Jeremy* (his play 2026-11-22)
  - Disable first the enemy with the most attacks, not the biggest crowd: at Podol Plaza (1:18) Jeremy's two round-1
    Sleeps took 18 orcs but no leader, the four orc leaders (two attacks each) reached the magic-users and SHAZAM went
    down in round 3; in the 44-orc fight a Sleep on the leaders put two down. *Jeremy* (his play 2026-11-22)
  - An enemy caster with Hold Person (or any disabler) is the first target, before any crowd: (Pool) Bane's Mace in his
    temple cost 194 HP and four members held and slain while he was free, 3 HP with him held in round 1. *Jeremy* (his
    play 2026-11-27)
- **Every disabler in round 1 on the boss's group;** clerics with Hold Person are round-1 disablers (three a cast on
  the humanoids in contact). (Pool) Norris the Gray, 5 lizardmen and 9 kobold leaders for 2 HP: Hold Person on Norris
  and two lizardmen, Stinking Cloud on his square (slain helpless at once), Sleep on the leaders; 27 orcs for 0 HP with
  two Hold Persons and two Sleeps; Grishnak (4:2) for 0 HP: the front three on him, Sleep and Stinking Cloud on the
  hobgoblins behind (the book's party: 3 of 4, each with deaths); the basilisk (2:15): Stinking Cloud in round 1, dead
  in round 1, 0 HP. *Jeremy* (his play 2026-11-22)
- **Big bands: every area spell in the first three rounds,** each on a different cluster: (Pool) six (Sleep x4,
  Stinking Cloud x2) took about 34 of 48 orcs and leaders out at Podol Plaza, won for 17 HP. *Jeremy* (his play
  2026-11-22)
- **Finish the helpless before they can act.** A sleeping or held enemy dies to any one blow, so you can keep killing
  the others until just before it wakes, then finish it. *Jeremy* + *book* + *seen* (Player 30) How long they stay
  helpless: Sleep 5 rounds a caster level; Hold Person 4 + 1 a level (cleric) or 2 a level (magic-user); Stinking
  Cloud's nausea d4+1 rounds. *code* (START.EXE spell table; GAME.OVR 0xF6C0)
- **Against a line of men-at-arms** (Pool's finale guards): round 1, Hold Person those in contact (three a cast, from
  the clerics) and Stinking Clouds (2x2, range 3) on the ranks behind them, no two overlapping and no ally inside; then
  every fighter strikes a clouded or held figure (one blow slays it) before any standing one. Twelve 8th-level guards
  fell in five rounds with nobody of ours down. Never walk into your own cloud's cells. *Jeremy* (Gold Box Guide 9:
  "extremely easy with the current setup") + *seen* (Gold Box Player 46, p46k2, 2026-11-22) (corrected 2026-11-22: Guide
  9 had the fighters on the standing ones while the others killed the helpless; Player 46's win struck the helpless
  first)
- **Backstab** (section 1): a fighter attacks first, then the thief attacks from the square directly opposite (Delay
  until the monster has moved). Damage x2 at thief levels 1-4, x3 at 5-8. *book* (Manual, Cluebook)
- A melee AIM offers only figures next to you, and the aim list runs nearest first. *seen* (Player 31, p31a2/p31b1)
- A fighter's sweep against weak foes (under 1 HD, one blow per level) comes only from his first blow of the round: any
  blow he strikes clears the sweep for the rest of the round. *code* (Combat Chat 44, GAME.OVR 0x13FCC)

**Missiles**
- Bows shoot twice a round; extra shots go to the first target, then to another if it dies. *book* (Manual)
- Shooting into a melee costs nothing and never hits a friend. Beyond a third of the weapon's range the target's AC
  counts 2 better, beyond two thirds 5. With an enemy adjacent only axes and spears (which also strike in melee) can be
  thrown. *code* (Combat Chat 32) + *seen* (side chat 2)
- Magic-users carry a missile weapon and shoot once their spells are gone, rather than guard (Jeremy's two made 82
  aimed missile attacks at level 1). *Jeremy* (his play 2026-11-22)

**Turns**
- Initiative is Dexterity plus a random number: high-Dex members act first. *book* (Manual)
- Take the free round when you surprise the enemy; Guard receives a charge; Delay lets slow casters or healers act
  after the melee settles. *book* (Manual)
- DONE in a fight opens GUARD DELAY QUIT SPEED EXIT. *seen* (Player 31)
- A guarding figure whose first blow fells the enemy stepping up keeps its other attacks and its move for its own turn;
  only a guard strike that spends every attack ends its turn (a guarding troll or multi-attack fighter can fell one and
  still act). *code* + *seen* (Combat Chat 51: GAME.OVR 0x12E22 / 0x142AB, DOSBox k220 seed 33333333)
- QUICK fighters guard when no enemy is in reach, so the first round can be lost while monsters close in. *seen*
  (Stojanow report)
- Space during a QUICK member's turn hands every QUICK member back to you; each gets its menu at its next turn. *seen*
  (Player 30, p30a1)
- In MOVE with MOVE LEFT = 1 (2 half-moves), only a straight step is left: a diagonal (3) ends the movement with no step
  and the menu comes back without MOVE. *code* (GAME.OVR 0x12F0D) + *seen* (Player 39's p37i1: ARN's Home)

**Healing in the fight**
- Keep members conscious: a member down at the fight's end gets none of its experience (section 6), and too big a gap
  sinks a run (section 3). Bandage the dying (section 6). *Jeremy*

**Undead and drainers**
- TURN first (section 3). Wights, wraiths, spectres and vampires drain levels, and a drained member can end "DEAD
  FOREVER". *book* (Cluebook) + *seen* (Players 7, 22) Protection from Evil doesn't stop it. *code* Bring magic
  weapons where they're needed (section 2); a spectre can't be turned below cleric level 5 (section 3).
- (Pool, 4:2) The wight and 5 ghouls: the clerics TURN first (every ghoul turned each time, the wight twice), then
  every blow on the wight (1-3 damage a hit, but every hit drains); Sleep and Hold Person don't touch undead. Lost or
  drained when the wight reached a cleric or ghouls paralysed the front. *Jeremy* (his play 2026-11-22)

**Enemies**
- Some monsters never run (morale 255). *code* (MON2CHA.DAX; Stojanow report)
- Some fights' monsters have fixed hit points, so every try faces the same total. *seen* (Stojanow report)
- **Killed trolls rise again** at full HP on their corner (top-left) square unless a figure stands on it: a fighter
  stands on a fallen troll's square at once (casters too once the front is clear). **Either square holds it** (the
  corner or the one below it); it rises when that square is free at the round's end. A member put on QUICK leaves the
  body to walk to the next enemy: hold the square with a member under your control (GUARD). *seen* + *code* (Combat
  Chat 51: DOSBox 2:20's trolls, k220 seed 33333333, a rise held by BRAM on the second cell, every draw as ours;
  GAME.OVR 0x313F3, the footprint table DS:0x2844; corrected 2026-11-23: "a member on its second cell doesn't hold it",
  Player 40's p40t1 rise came after ARN went on QUICK) (Pool) In the Slums' troll room Jeremy's win kept KABOOM on
  27,11 and MISS BLESS on 25,11 and 25,9: no troll rose. **Kill the troll that starts in contact (27,11) first:**
  blows in round 1, Stinking Cloud on it, slain helpless in round 2; in his six lost tries it lived and took the clerics,
  in his win (deathless, 12 rounds) two Sleeps then took both ogres and the other trolls came one at a time. *Jeremy*
  (his play 2026-11-22) **End the MOVE with Enter:** Esc undoes the whole MOVE (the figure goes back where it began),
  which is why the steps in Players 38-39's logs never held (32 of 32). *seen* (Player 38, p38e1/p38e3, Pool's kobold
  throne room; corrected 2026-11-22: Gold Box Guide 6 from Players 38-39's logs, and Player 40, p40t1-t3 in DOSBox, the
  Slums' trolls)
- A tiger rakes (two more 2d4) only when both front claws hit in one attack; the bite doesn't count. *code* (Combat
  Chat 37, GAME.OVR 0x13EED / 0x161CD)

**Between waves**
- (Pool) The original asks CONTINUE BATTLE: YES NO; YES plays rounds with no enemy up, for cures and bandages before
  the next wave (the book's "Continue Combat to heal"). *seen* (Player 38, p38e1/p38e3)

**Fleeing**
- **Fleeing:** MOVE into the field's edge asks FLEE: YES NO; YES gets the member away at once if no enemy can see him,
  else only if his movement halved beats the fastest enemy's (a d2 on a tie), otherwise ESCAPE IS BLOCKED and **his whole
  turn ends**: a loaded member (movement 6 or 3) against kobolds or faster foes can lose round after round at the edge
  (five blocked tries in a row: DOSBox flee_k6, Combat Chat 47; corrected 2026-11-23 from "he can go on moving"); shed
  load or slow the foes first. Unready heavy armour to raise movement, and retreat early. The enemies still finish the round after the
  last member is gone (8:27's eighteen kobolds took their turns before THE PARTY HAS FLED). *book* (Manual, Cluebook) +
  *code* (GAME.OVR 0xA413 / 0x13465, Combat Chat 40) + *seen* (Combat Chat 41, DOSBox: ARN at movement 9 got away from
  kobolds at 6) (corrected 2026-11-22: the book's "movement at least the fastest enemy's")
- If the whole party flees, every unconscious or dead member is lost for good. Never flee and leave bodies: bandage the
  dying, or reload. *book* (Manual)
- Don't step away from a figure that ended its turn without striking (it GUARDed, cast, or walked and didn't reach) while it still has blows: as you leave it strikes with every blow it has left that round, not just one; a 3/2 fighter on GUARD beside a fleeing monster gets both blows (*code*, seen: GAME.OVR 0x13372 and START.EXE 0xBA:0x2637; DOSBox k220z seed 10203040, Combat Chat 52).
- A caster in a fight turns to face the spell's aim, and a spell with no aim (Bless, Mirror Image, Shield and the like) turns the caster to face north: a caster with foes to its south then has them at its back (struck from behind; and once it has had its turn and taken a blow, a foe leaving from behind it gets no free blow from it); cast self spells before the line closes, or with foes north of the caster. *code* + *seen* (Gold Box Combat Chat 55: GAME.OVR 0x27DCA; DOSBox mik1, BAKSHI's facing east to north at the Mirror Image draw).
- Outdoors a spell aimed by MANUAL can't be put on a river or low-ground square (seen through but not walked): no TARGET there, so aim an area spell on a figure or on plain ground beside the group. *code* + *seen* (GAME.OVR 0x1585B; DOSBox, 8:27's band, LIRA's Sleep; Combat Chat 64)
- Hold Person and Sleep never on undead: Jeremy's Hold Person on a wight and two ghouls (4:2) was UNAFFECTED on all three, and that fight cost 116 HP with three down; the wight fights he won cleanly (2 HP each) were TURN first, wight and ghouls forced to flee. *Jeremy* (his play 2026-11-26)
- Walking past a ghoul draws its free attack, which can paralyse the walker: in the original he still strikes once that turn (DOSBox, lab check 544: CEDRIC paralysed as he stepped, then ATTACKS GHOUL), but from his next turn on he is helpless and any hit slays him; walk around paralysers or kill them first. *seen* (lab check 544; Combat Chat 66, P121)
- TURN only when the undead are dangerous (drainers, paralysers: wights, ghouls); against weak ones (skeletons, zombies) fight them: turned undead run, and running them down costs more time than killing them (Jeremy won Sokal Keep's five skeleton-and-zombie fights by melee, 5-24 HP each). *Jeremy* (2026-11-26 15:53)
- Undead and Fireball: TURN first, then Fireball the turned ones while they flee (Jeremy's mummies: TURN, two Fireballs, 0 HP). *Jeremy* (his play 2026-11-26)

## 6. After a fight

**Win, lose or reload** (*Jeremy*, 2026-11-20: "a human would load the game")
- **Reload** on a wipe, a member dead, a level drained, a permanent ability loss, a key item lost, petrification, or
  anything that would cost a human player about an hour with no obvious gain, **unless** a temple cures it at a price
  the party can pay and reach.
- **A death means a reload**, even though Raise Dead (5500 GP) is affordable: a human would rather replay the fight than
  pay and lose Constitution. Raise Dead only when reloading would cost an hour or more. *Jeremy* (2026-11-20) (Pool)
  Raise Dead costs 1 Constitution and, at CON 14 and up, the hit points that came from the old Constitution bonus.
  *code* (Combat Chat 34; main chat 26's lab) + *seen* (RHIANNON CON 14 -> 13, up at 1 HP; check 111, main chats
  66/73)
- **The Manual of Bodily Health makes one death cheap:** while it is unread and 5,500 is in hand, raise a member
  killed in a won fight instead of reloading, then have them read it (CON back after 31 days). A cleric or magic-user
  at CON 18 loses no HP to Raise Dead; a fighter about 1 a level. Reading it at CON 18 gains nothing. Two deaths, or
  the Manual read: reload. *Jeremy* (2026-11-23 06:57) + *code* (party_member.gd raised_from_dead, con_hp_bonus;
  spell_caster.gd Manual) (Pool)
- **A win with a member dead counts as a loss** (but for the Manual exception above). Several "wins" in the original were losses by this rule. *seen*
  (Players 7, 8, 13)
- **Unconscious is not dead:** 0 HP with status UNCONSCIOUS (4) heals; DEAD (6) is dead. *seen* (Player 8)
- **Reload and change something** (a different seed, a different plan): the same seed and the same keys can replay the
  same dice and the same loss. *seen* (Player 14, p14b3/p14b4) **Judge a stuck-list try by round 1:** name what round
  1 must achieve, reload at its end when it fails, change one thing (Jeremy reloaded three of six troll-room tries in
  round 1, each with a different opening). *Jeremy* (his play 2026-11-22)
- Unsure whether a human would reload? Ask Jeremy (Players: through the Lead). *Jeremy*

**Experience**
- **A member down ends the trip:** back to town, rent a room, heal them at once, unless a Cure Light Wounds in hand
  brings them above half their HP. A downed member can't fight, and at a fight's end gets none of its experience (the
  next line). *Jeremy* (2026-11-29 11:23)
- (Pool) **Clearing the Slums takes 25 won fights**, set events and wandering bands together: each adds 1 to 0x4ABB
  and the 25th sets it to 254, the Slums cleared, so City Hall's clerk pays the Slums' reward (2,700). *code* (ECL2
  block 20, 0xB69C-0xB6BB, called from 14 places: 12 set events, the sack-of-grain fight, the band fights)
- (Pool) **The Slums: bands first, then the treasure** (Jeremy): wander near the entrance, a Sleep on each band, home
  to the inn when Sleep is spent or a member is down; **the bands stop at 15 won** (0x4A80, its own count: the move and
  rest generators exit at 15, 0x9B32, 0xADD6); then every pile and set event, which takes the clearing count to 25;
  then City Hall. *Jeremy* (2026-11-29) + *code* (ECL2 block 20; to see in play)
- (Pool) **Most experience is treasure, and it comes with finding it.** A fight's or a find's experience is the
  monsters' worth **plus the pile**: the coins' gold (200 copper = 1 gold), 250 a gem, 2,200 a piece of jewellery, 400
  for each plus of a magic item (the Slums orcs: 60 + 4 + 400 = 464). A pile left on the ground still counts. **City
  Hall's commission rewards are treasure finds** too, so their experience is their pile's (the Slums 2,700, Norris
  1,250, Sokal Keep 7,850, the graveyard 58,750). **Pool's charts:** every treasure and every City Hall reward with its
  XP, by area and tier: `docs/strategy/poolrad-treasure-xp.md`; every random band's XP and loot, the hunting list:
  `docs/strategy/poolrad-hunting.md` (Gold Box Guide 15, 2026-11-29). Bands give ~20 a member a
  fight and run out. **So the method, a loop:** go and get treasure (whatever is safe) -> train -> complete the fights
  now winnable -> turn in the commissions at City Hall -> repeat. Bands only to close a small gap. *Jeremy*
  (2026-11-29 08:17, 08:40) + *code* (spoils.gd, GAME.OVR; ECL3 block 8) + *seen*
  (Players 59, 67, 68; Gold Box Guide 15)
- (Pool) **No experience for the downed:** a fight's experience is divided among the members still standing and given
  only to them, so an unconscious or dying member at the fight's end gets none. *code* (Combat Chat 34; GAME.OVR
  0x58A0, 0x58D3) + *seen* (main chat 73, check 141's gnolls: DIRTEN unconscious at 23435 before and after)
- (Pool) **The experience split:** a single-class cleric, fighter, magic-user or thief with the prime requisite over 15
  gets 10% more (93 -> 102; no bonus for paladins or rangers); a multi-class member's share is halved (two classes, the
  magic-user/thief too) or thirded (three) even once one class is capped, so the capped part is lost. *seen* (main chat
  73, check 141) + *code* (GAME.OVR 0x58D3, main chat 96)

**The dying**
- Bandage the dying at once; heal anyone unconscious before the last enemy falls if you can (section 5). *book* (Manual)
  + *Jeremy*

**Level drain**
- **Never accepted:** reload, unless a Restoration scroll is in the packs: then use it at once (a second drain before
  restoring can break the character). *Jeremy* **After every fight with a level drainer, check every member's level
  before saving;** never save over the last pre-fight save until then (Jeremy missed two drains from 4:2's wight, saved
  over them three times and lost about an hour). *Jeremy* (his play 2026-11-22)
- **Temples don't restore levels:** Pool's temples sell no Restoration, so a drained level comes back only from a scroll.
  *code* (GAME.OVR 0x4819-0x4EEB; Combat Chat 32)
- Each Restoration gives back one level, but to the class whose next level costs least, not the drained one, and the
  average HP drained: a multi-class drained twice can come back with a level moved to another class. *seen* (Combat
  Chats 5, 32)
- Check gear after a drain and a Restoration: a sword came back unreadied. *seen* (Player 33)

**Poison, disease, petrification**
- Slow Poison keeps a poisoned member alive until a temple. *book* A member *killed* by poison stays dead after the
  temple's Neutralize Poison (it only removes the poison): cast Slow Poison first (back to 1 HP, standing), then
  neutralize. *code* (GAME.OVR 0x4CC9; main chat 68)
- A mummy's touch brings disease, which stops all healing (it killed a member during day rests): cure it at once, by
  the cleric's Cure Disease (camp) or the temple. *book* (Journal) + *seen* (Player 25) + *code* (spell table)
- Petrification: the temple's Stone to Flesh. *code*

**Taking the loot** (what to keep: section 2)
- The selected member is the one who takes loot; End and Home change who that is, and the highlight on screen doesn't
  show it. *code* (DS:0x5D92; Player 10)
- A member who refuses an item for weight refuses anything heavier: skip them for those. *seen* (Player 29, p28j1)
- A fallen NPC is dropped after the fight and his items go into the treasure, where you can take them back. *seen*
  (Player 11)
- A BLESS or PRAYER cast in a fight's last rounds stays on after it for its minutes left (the end save keeps them: BLESS up to 5, PRAYER 3), so a fight one or two steps later can start blessed; and a member at the load can TAKE no coins at all (the amount asked must fit under the ceiling: not even part of it), while SHARE puts the pile on whoever still has room. *seen* (DOSBox, 8:27's band kobolds, main chat 137, checks 528-530).
- Heal between back-to-back fights where drainers roam: Jeremy's fighter went into a third wight fight at 9 HP. *Jeremy* (his play 2026-11-26)

## 7. Resting and camping

**Rest in town for spells** (Jeremy, 2026-11-29 17:34: "One of the things I consistently did was go back to town to rest. I generally (not always) only rested where I knew I wouldn't be attacked. Going back to town to get spells saved time because the spells make the fights go so much faster."): rest at the inn or on a square known to be safe, not where bands come; go back for spells rather than fight on without them. An area that counts its fights per visit (Podol Plaza: the count is 0 again on entry) is the exception: look for its safe squares (Podol's on-rest gives no band where [C04F] is 132 or 138: ECL1 block 18 0x9914). *Jeremy* + *code*

**How rest works**
- While the party rests, the game rolls d100 against the area's encounter chance every 5 minutes. *code* (GAME.OVR
  0x24BC9; Player 3)
- An interrupted rest keeps only the spells already memorized (section 3). *book* Resting heals only 1 HP a day: real
  healing is spells and temples. *book* (Manual, Cluebook)

**The healing loop** (*Jeremy*, 2026-11-20)
1. After a fight, cast the Cure Light Wounds you have.
2. Rest to memorize more and cast them.
3. Repeat until everyone is full, then memorize the fighting spells.
In ours, SETTINGS REST REMEMORIZES saves the menu steps.
(Silver Blades) FIX does the loop in one command, but with Cure Light Wounds only, and heals no diseased member until
Cure Disease is cast (Curse's cluebook: FIX casts all cure spells). Which spells it uses: **unconfirmed** (request).
*book* (Silver Blades Manual p.8)
(Pools) FIX only heals and no longer re-memorizes (use REST); in some areas REST and FIX aren't offered. *book* (Pools
Card panel 6)

**Where to rest**
- **When a rest is interrupted, go to the inn instead of camping again.** *seen* (Player 14, p14b3)
- **On the way to a fight in an area with no camp, cast no cures:** the healing memorized for the fight is all the fight
  gets. Heal on the way only by resting where a camp is allowed. *seen* (Gold Box Player 44, p44r1, p44f2: Pool's throne
  room, 8:13, six Cure Light Wounds spent on the trip, no cure left for wave 2's CONTINUE BATTLE, and wave 3 destroyed
  the party)
- **Some places are only safe to rest at the inn:** camps there were interrupted 4-5 times and members died. *seen*
  (Players 15, 19, 25; Pool's list is in poolrad.md)
- **While an alarm holds,** patrols come to camps and wander more: use memorized cures and rest at the inn. *seen*
  (Players 3, 27; Pool's Valjevo)
- **In a scripted camp** (an ally's camp, a siege), each rest can bring the next wave. *code* (Player 20; Pool's nomads)

**The inn**
- An inn charges once per stay; resting there is cheaper than temple cures. *book* (Manual, Cluebook)
- (Pool) A second visit to New Phlan's inn does nothing until the party steps off its square and back. *code* (ECL
  0x4A07; Player 12)

## 8. Exploring

**Encounters and parley**
- **FLEE at "THEY RUSH TOWARD YOU" doesn't avoid the fight:** five FLEEs out of five went straight into it. *seen*
  (Player 26, Stojanow report)
- **The same encounter can come with or without a parley:** a reaction roll can give COMBAT WAIT FLEE ADVANCE where a
  friendlier roll gives PARLAY. *seen* (Players 7, 24)
- (Pool) **A wilderness band the party surprises** ("YOU SURPRISE A GROUP OF ...") leaves at once on WAIT, with no
  fight and no further menu. *seen* (Player 36, p36t2 on 6:25: wild boars twice, centaurs once)
- **Watch the default:** a menu whose default is COMBAT can kill a friendly NPC (a trader); choose PARLAY to deal with
  him. *seen* (Player 26, p26b5)
- **How to parley:** Abusive with nasty intelligent groups, Nice with neutral ones; let a high-Charisma member speak.
  *book* (Cluebook)
- **SURRENDER isn't always the end:** against a ransom demand it costs coins and items but keeps the rescue. *code*
  (Player 25; Pool's example in poolrad.md)
- Some fights can be put off with LEAVE (section 4).

**Traps**
- **If the loot is worth the risk, clear the trap;** otherwise AVOID TRAP, which keeps the party safe but leaves the
  loot. *Jeremy* + *seen* (Player 22) AVOID followed by EXAMINE rolls the trap again; once it went off. *seen*
  (Player 22)
- Finding a trap rolls against the party's *best* value, not the average: the best finder counts. *code* (ECL 3:14;
  Player 22) The cleric's Find Traps (camp) before a known trapped area (section 3).

**Locks**
- **PICK once with the best thief, then BREAK or BASH.** At a locked door every member rolls a d100 to pick. *seen*
  (Players 14, 22)
- **With nobody knowing Knock:** PICK, then BASH. After a failed PICK and BASH, a door offers only KNOCK on later
  bumps: have Knock memorized before coming back. *seen* (Players 17, 21)
- **BASH opens locked doors** (the strongest member: exceptional Strength): bash again (a **barred** door needs
  Strength 18/91+ to bash in Pool: *code*, Player 66; Jeremy bashed the Library's with fighters at 18/00, 2 in 6 a
  try; the Gauntlets of Ogre Power give 18/00; else Knock); Knock can be learned after Stinking
  Cloud (or first, with a Stinking Cloud scroll to SCRIBE at once). *Jeremy* (2026-11-28 19:58, 20:00, 20:03)

**A magic-user's first level-2 spell is Stinking Cloud**, unless a scroll of it is at hand: then
  the level-2 choice may be another (Knock, say) and the cloud is SCRIBEd from the scroll at once. Training lets a
  magic-user learn one new spell a level; otherwise Knock, Mirror Image and the rest come after it. *Jeremy*
  (2026-11-28 19:58, 20:00, 20:03)

**Secret doors and hidden treasure**
- **Search where you know things are:** the game gives human players clues (the text, the Journal, the cluebook).
  *Jeremy* Pool's known places: poolrad.md's gear map.
- A secret door may not be found by walking into it (a bump just runs the square's script again): **LOOK** found it at
  once. *seen* (Player 16)
- On a secret-door square each member rolls to find it, 1 in 5 (2 in 5 for elves and half-elves); **SEARCH** raises
  the chance and also finds trap doors with loot. *code* (ECL 7:22, 1:24; Players 21, 25)

**Scripted squares**
- **If a square's script turns the party back, don't keep stepping:** each try rolls the area's encounters, and one
  party fought on until it was destroyed. *seen* (Player 14, p13b6)
- **Read the text box, not only the bottom row:** a question can appear as a vertical menu drawn over the walking menu.
  *seen* (Player 28)
- **Some questions come only on a bump** (stepping from the square while facing a way), not on stepping onto it: on a
  square that should ask something, bump each way. *code* + *seen* (Player 28; Pool's example: Valjevo's gate)
- **Exits and boats move the party:** step onto them deliberately. *seen* (Players 15, 22)
- **On a wilderness band** each arrow moves the party one square without turning; a square it can't enter leaves it
  where it is. *seen* (Player 10)

## 9. Town

**Training**
- Train as soon as anyone qualifies (section 4); **clerics train first:** their extra healing makes earning the next
  fees easier. *Jeremy*
- **Training costs 1000 GP worth of the trainee's own coins** (any coins, platinum included), and only conscious
  members train. *code* (party_member.gd, the original's "TRAINING COSTS 1000 GP." and "WE ONLY TRAIN CONSCIOUS
  PEOPLE") + *Jeremy* Before training, sell what's needed (APPRAISE, then SELL; APPRAISE also offers KEEP, which takes a
  jewel off the coin count), POOL the party's money, then SHARE (or TAKE by hand: SHARE can strand money, below) so that each trainee holds the fee. *seen* (Player 15;
  main chat 66)
- The fee comes out of the member's coins. Change was seen given in gold, not platinum (Player 3), and in silver (main
  labs, chats 8 and 10): *seen*; which coins and when: **unconfirmed** (request).
- (Silver Blades) **Training is free,** and so is the temple's healing; identifying an item costs 100 gp (Curse 200). A
  member with XP for two levels trains one and keeps one point short of the next; whether Pool and Curse do the same: **unconfirmed**.
  *book* (Silver Blades Manual pp.4, 10; Journal p.5)
- (Pools) Temples free; identifying costs 100 platinum; most halls train free, but some charge (10 gems, a 100-platinum
  bribe). *book* (Pools Manual p.9; Cluebook pp.31, 63; strategy/pools-of-darkness.md section 4)
- A multi-class trains in the hall's class when that class is ready, even if a slower class isn't. *seen* (Player 3)
- (Pool) **Hit points gained at training:** one roll of the trained class's hit die (at least two-thirds of the die at
  level 1), plus the Constitution bonus, divided by the member's number of classes, at least 1. A multi-class training
  one class gets that one roll divided by its class count. *code* (Player 3; main chat 71: GAME.OVR 0x1DBB4 / 0x1DB4C;
  ours the same, matched in check 103) The die is rolled once (no better-of-two). *seen* (the original's traces,
  checks 96 and 103, main chats 64-65)
- (Pool) The training hall's caps: fighter 8, thief 9, cleric and magic-user 6 (section 1). *book*

**Money and savings**
- **Don't oversell:** sell only what pays for this trip's training and needs. *Jeremy*
- There's no bank: keep value light. Gems and jewellery, kept unsold (APPRAISE, KEEP), are the lightest store of value;
  coins all weigh the same each, so carry platinum (1 = 5 gold) rather than gold; useful magic (potions, scrolls,
  wands) is worth keeping. Convert gems when the next training comes due. *Jeremy* + *book* (Manual)
- (Pool) **Shops change coins into platinum:** any purchase regroups the buyer's whole purse into platinum and gold (the
  part under a gold piece is lost; silver, copper and electrum too), and a sale pays in platinum and gold. So buying
  something cheap turns a member's gold into platinum, a fifth of the weight. *seen* (main labs, chats 8 and 10;
  party_member.gd `pay_gold_in_shop`, `receive_gold`)
- (Pool) **A member at his most (load = allowance + 1500) can neither buy nor be given coins by TRADE.** To lighten
  everyone at once: at a shop POOL the whole party's money, make one purchase (the pool regroups into platinum and
  gold), then each member TAKEs a set amount of platinum. *seen* (Player 38, p38a1/p38a2 at New Phlan: movement 3 to
  9+)
- **SHARE in a shop can strand money:** it may leave coins on the pile ("YOU HAVE LEFT SOME MONEY HERE"), and in the
  original (ORIGINAL'S BUGS on) it can fill every member's load with phantom jewelry so no one can TAKE the rest: TAKE
  by hand to the members with room instead. *seen* (main chat 78, checks 176-177)

**Shops**
- **Sell spare gear on every town trip** (section 2). *seen* (Player 27)
- **Unready an item before selling it:** SELL does nothing to a readied item, with no message. The price comes in the
  largest coins (7 GP as 1 platinum and 2 gold). *seen* (main chat 65, check 101)
- A seller too loaded to carry the coins gets what fits; the rest goes on the shop's pile ("OVERLOADED. MONEY WILL BE
  PUT IN POOL."). *code* (GAME.OVR 0x22E47; Combat Chat 32) (Pool) **POOL before you APPRAISE and SELL gems:** an
  overloaded member gets the gem's platinum only up to his room (the rest goes to the pool), and KEEP is offered only
  when the gem still fits (load and 16 items). *seen* + *code* (Tyr's temple, GAME.OVR 0x269D3 / 0x24E8C; main chat 74)
- **Coins POOLed in a shop stay in the shop;** leaving asks whether to go back for the money. *seen* (Player 12)
- **Buy plenty of darts for the magic-users on every trip;** other ammunition only when you run out (section 2). *Jeremy*
- The first item list in a shop can open one item down, with the highlight kept from an earlier menu: check what's lit
  before BUY or SELL. *seen* (Player 2)

**Temples** (Pool; *code*, GAME.OVR 0x4819-0x4EEB, Combat Chat 32; the same prices at every temple: *seen*, Player 3)

| Cure | GP |
|---|---|
| Cure Light Wounds | 100 |
| Cure Serious Wounds | 350 |
| Cure Critical Wounds | 600 |
| Cure Blindness | 1000 |
| Cure Disease | 1000 |
| Neutralize Poison | 1000 |
| Stone to Flesh | 2000 |
| Remove Curse | 3500 |
| Raise Dead | 5500 |

- **Never pay a temple for healing your clerics can do for free, unless death is on the line.** *Jeremy*
- No Restoration: drained levels come back only from scrolls (section 6). Neutralize Poison is charged even for a member
  who doesn't need it; Cure Disease asks first. *seen* (Player 25)

**Hours**
- (Pool) The shops, City Hall and the training halls lock from hour 14: rest at the inn until midnight first. *seen*
  (Player 15, p15d1)

---

## For the lanes

Tool and method notes behind the guide's lines; players can skip this.

- Map squares can carry flag bits that a "walk round every event" route treats as events (Valjevo's 32/64 bits): name the real events to avoid instead (Player 29, p29b1; *read in the code*, GEO5 blocks 3-5).
- **The spell lab's method** (Combat Chat 33): *Seen in the original* unless marked: controlled fights in DOSBox, lab saves with one caster (BAKSHI, a half-elf cleric 1 / fighter 1 / magic-user 1) holding 21 copies of one spell; the computer-cast fights (QUICK, MAGIC on) matched ours draw for draw (9 fights, now in regress.sh), so ours' labelled log is the original's fight; Stinking Cloud cast by hand (combat33/handcast.py). Durations are rounds; "level" is the caster's level in the spell's class. Target type so far: kobolds (the kobold caves' net trap, 20 kobolds) and the Slums orcs; large monsters and undead come next. **Since Combat Chat 34 the hand-cast fights replay in ours** (the lab key `handcast=`): seven fights, six match the original draw for draw.
- Not yet measured: large monsters (ogres, trolls), undead, and bigger samples on orcs (a bigger orc band than the Slums' four).
- **The reload rule in the Player's tools** (Player 32): `OP_RELOAD=1` (plans.py `reload_rule`, read from the record: levels 0x96-0x9D, levels drained 0x74, abilities 0x10-0x15, status 0x10C; key items and temple cures not yet), lab `p32/reload.sh` goes on from the last clean checkpoint (Player 32; *read in the code*).
- **TURN first in the Player's tactics** (Player 32): - With undead on the field, the clerics TURN first (once a fight each) before casting or fighting (Jeremy, 2026-11-20; tactics.py since Player 32; results to be added as the graveyard redo shows them).

## Inbox

Lanes append new lessons here, one line each, with the source tag (*seen* / *code* / *book* / *players* / *Jeremy*)
and where it was learnt. The Lead folds them into the sections daily and clears this list.
- *seen* (Combat Chat 71, DOSBox, 4:21's huge scorpion, lab fixture sk_scorp0): Sleep aimed at a monster next to the caster takes the caster's own square too: a lone ARN fell asleep, the scorpion was untouched, and it slew him helpless. Aim Sleep so the caster stands outside its area.
- *seen* (Player 58, party A, Kuto's Well 8:29, 2026-11-28): a weak party (6-8 HP members) that camps again after a rest is interrupted, in an area thick with bands, loses: two wipes in a row; the inn trip on the first interruption (walk out, rest in town, come back) won the next try. Walking on hurt with cures only (no camp) lost too (p58e1): heal, but leave at the first interruption.
- *seen* (Player 60, Pool in DOSBox, 2026-11-28, p60c1-d3 and p60e1): **a hall's training is paid from the trainee's own purse** (1000 gp): after a sale whose money is SHAREd, nobody can pay and TRAIN does nothing (no message); pool the money to each trainee (TRADE) before the halls.
- *Jeremy* (2026-11-28 20:03, Gold Box Guide 15): **Gauntlets of Ogre Power make BASH easy**: they set Strength to 18/00, the best basher, so a party that has them hardly needs Knock for locked doors. (Pool: Grishnak's treasure, 4:2 3,11, and the Zhentil outpost's dwarf, 6:28; main's gear map.) The original's BASH roll by Strength (the 1e open-doors table: 18/00 is 5 in 6, 2 in 6 for a locked door): **unconfirmed** in the code.
- *seen* (Player 64, Pool in DOSBox, 2026-11-28, p64b2-b6 and the grade at p64b3/e08): **memorize before every door, not only heal**: a camp that only cures leaves the spent Sleeps empty, and the next fights open with no magic-user spell (5 losses in a row at level 1); and **scale mail weighs 400, which alone drops movement to 6** (chain 300 and banded 350 keep 9).
- *seen* (Player 66, 2026-11-29, Pool, the original; README "Player 66"): **READY something after training:** the original kept MIRA's load from before the 1000 gp fee (record 0x102 1174, movement 6, after the fee and a rest) until a READY recounted it (144, movement 12). Also: a hired NPC won't TRADE an item away, so give him nothing he should pass on; and at a shop, POOL, take back only platinum and gold, and leave (GET YOUR MONEY NO) to drop heavy copper and silver.
- *seen* (Player 67, 2026-11-29, Pool, the original, p67c1, CHRDAT byte 0xAC): **a fight's XP goes only to the members standing at its end**: CORVIN and BROK, at 0 HP when Norris fell, got nothing while the rest got +275; heal a downed member before the last foe dies when you can. And **a rest that draws bands can chain** (p67f2: 18 bands in a row at Kuto's Well's top, then 4 lizard men destroyed the party with its spells spent): after a band or two, go home rather than rest again.
- *code* + *seen* (Gold Box Guide 15, 2026-11-29, party A's save p68e1/rtown8 against ECL2 block 20): **hidden treasure shows only with SEARCH on as the party steps there** (the script tests 0x6DCA = 1): party A walked the Slums with it off and missed the leather bag, the valuables (the hobgoblins' fight won, 0x4ACE 250, the pile not found) and the floorboard chest. In Pool 15 finds need it (poolrad-treasure-xp.md marks them); check each area's piles against the chart before leaving.
- *code* + *seen* (Player 69, 2026-11-29, Pool, the original; Talonius' SleepHandler, v1.3; README "Player 69"): **Sleep's pool is 4d4 hit dice, spent greedily in target order at a cost per figure** (level 0-1: 1, 2: 2, 3: 4, 4: 6, a level-5 monster 10, anything higher 20): a Sleep aimed where an ogre stands spends the pool on it (about 6 in 10) and leaves its hobgoblins awake (p69d2, m1); aim it at a bunch of small figures (p69m3: the box room's closest try).
- *seen* (Player 70, 2026-11-29, Pool, the original, p70b14 against p70d2, byte 0xAC): **a member down when a pile is found gets no share of its experience, as in a fight:** DURGIN at 0 HP at the Slums' bag and treasure room ended at 56 XP to the others' 2,003; with everyone up (redone) all six shared. Cure the downed before stepping onto a treasure's square (the tools: `allup`).
- *code* + *seen* (Player 71, 2026-11-29, Pool, the original; GAME.OVR 0x1695F as our main.gd's door roll; p71l3, Mendor's Library 2:15 8,1 S): **a wizard-locked (kind 3) door bashes only for strength 18/91+** (18/00: 1-2 on a d6; 19-20: 1-3) and **a failed BASH leaves the menu until the party steps onto another square**: step off and back and BASH again (it gave at the seventh try).
- *code* (Player 72, 2026-11-29, Gold Box, the original's ECL; README "Player 72"): **a parley menu's answer is the script's, not the tone's**: Pool's Podol goblins fight on NICE and MEEK and let HAUGHTY pass on the party's strength (ECL1 0x9C31); read the PARLAY's ON_GOTO before trusting a polite answer.
- *Jeremy* + *code* (Lead chat, 2026-11-29 21:14): **movement 6 is acceptable when it comes from armour.** Buy the party plate mail once the coins allow: in the original **bracers add their plus on top of body armour** (an AC-0 item's plus stacks; only the best body armour counts, the shield adds; Talonius' ArmorAdjustHelper, ours' party_member.gd recalculate), so a fighter/thief in Plate Mail and a Shield with Bracers AC 4 is AC -4. Plate or a shield bars thief skills (leather or none only): let the fighter BASH instead.
- *Jeremy* (Lead chat, 2026-11-29 21:20), **every AD&D Gold Box game: lower each member's AC as far as is reasonable** ("a very easy upgrade that will make the party much more capable of survival"): the best body armour the coins allow, plate as soon as affordable, a shield where the class allows; movement 6 from armour is fine. Buck Rogers (not AD&D): check its AC rules when its turn comes.
- *seen* (Player 73, 2026-11-29, Pool 4:2 and New Phlan): **never READY an unidentified necklace or ring "to try it"**: a Cursed Necklace readied (AC -5) can't be taken off until a temple's REMOVE CURSE (3,500 gp in Pool); and **aim Hold Person at the enemy's figure, not at a cell a fighter may walk onto** (p73c3: TOMAS's Hold caught GARRET).
- *seen* (Player 74, 2026-11-30, Pool New Phlan, p74j1): **test armour on the sheet before choosing**: DURGIN (dwarf F4/T4, Bracers AC 4, Shield +1) read AC 1 in Plate Mail and AC 2 in Leather Armor +4; plate kept for hard fights (Jeremy's low-AC rule), the leather sold for 7,500 gp; bracers never add to body armour.
- *seen* (Player 75, 2026-11-30, Pool New Phlan, p75e2-h2): **turn worthless copper and silver into platinum with one small purchase paid from the pool**; at about 7,600 pp a party of six is at its carrying line (armoured members waived only while unreadied gear and coins fit the allowance), so plan the spread before training day, and visit shops before hour 14 (New Phlan locks its doors then).
- *Jeremy* (2026-11-30 11:57, to the Lead): **a Flail +1 is a better weapon than a Hammer +1** (keep the flail for a cleric; sell the hammer). Party B sold Sokal Keep's Flail +1 and ALWYN wields the Hammer +1: the next magic flail found goes to a cleric.
- *seen* (main chat 169, 2026-11-30, Pool 4:2's ghouls in DOSBox, check 626): **to drink a potion in a fight, READY it first, with a hand free**: USE on an unreadied potion only flashes MUST BE READIED, and READY is refused while a weapon and a shield fill both hands (unready the shield, READY the potion, USE: the turn ends); CEDRIC's type-84 potion couldn't be readied by the cleric even with a hand free (likely the item's class rule: check before relying on a potion).
- *Jeremy* (2026-11-30 11:59, to the Lead; ideas Decisions 2e12402): **the gear review: every equipment choice weighs AC, THAC0 and damage.** At each town step before any sale, and whenever an item is found: for each member, every item held or sold in the shop that the class may use; weapons by expected damage a round (hit chance at AC 5 and AC 0 from THAC0, strength and the plus, times average damage with strength, times attacks); armour, shields, bracers, rings and cloaks by the AC the sheet shows after readying (bracers do not add over armour: Player 76's sheet); each item to whom it helps most, the front line first; never sell an item that beats what someone uses (keep the best spare of each kind); special weapons (+3 vs undead) kept for their fights.
- *Jeremy* (2026-11-30 12:05, Gold Box Guide 15's review of the 11:59 gear review; *book* where marked): **five changes to the gear review.** (1) **Weapons scored against the next marker's enemies** (their AC and size from the monster records), AC 5 / AC 0 the fallback: AD&D weapons hit large creatures harder by kind (long sword 1d8 / 1d12, broad sword 2d4 / 2d4+1, two-handed sword 1d10 / 3d6: *book*, the 1st-edition Players Handbook) and much of Pool's later foes is large. (2) **Weapon and shield as one choice:** a two-hander or a bow means no shield; compare each fighter's sets (one-hander and shield; two-hander; bow then a melee weapon), not each item alone. (3) **Ranged weapons scored too,** not set apart: bows fire twice a round (*book*, 1st edition; Pool's rate to check); the arrows go to the members who can shoot, the count watched. (4) **Each item where it adds most over what the member uses now** (the Gauntlets add nothing to an 18/00 fighter and most to the weakest arm in the line), the front line breaking ties. (5) **Saving throws beside AC:** rings and cloaks of protection improve saves (Stinking Cloud, Hold, breath, paralysis); the table shows each member's saves before and after readying, read from the sheet. **Smaller:** test weapons on the sheet as armour is (ready it, read THAC0 and damage); spares ride with whoever has room, marked as spares, movement checked; consumables in the same review (the Magic Missile wands to a back-line caster, extra healing to the front, scrolls to who can read them); identify an item before readying it (Curse's cursed bracers).
- *seen* (Player 76, 2026-11-30, Pool's Temple of Bane and troll room): **start a scripted big fight where you stand ready, not where it finds you**: a fight that fires on leaving (the temple's door) is better begun on purpose with full spells, Bless and scrolls readied than met on the way home half-spent (one wipe, then a win at once); and spare the big spells on the walk in (`spare`), not only after it.
- *code* + *seen* (Combat Chat 74, 2026-11-30; Talonius' Pool v1.3 combatai.pas, read only; DOSBox: Player 71's p71c2 and the kobold caves' net trap): **never leave a QUICK member on darts alone: give a dart thrower a dagger or staff too.** With darts as the only weapon, a computer-run turn whose target is out of reach while an enemy stands beside it never ends (the original's bug 29): the fight hangs and only quitting the game ends it. A bow or sling is safe (put away for fists when an enemy comes adjacent).
- *seen* (Player 77, 2026-11-30, Pool's graveyard, p77p1, p77r1, p77w1): **a member put on QUICK gets the game's own weapon choice**: GARRET took up his spare Broad Sword +1 in place of the two-hander +3 vs undead (twice), and ALWYN threw his Hammer +1 (a thrown weapon) and the pile gave it to GARRET; after any fight with QUICK members, check each readied weapon and fetch thrown ones back.
- *Jeremy* (2026-11-30 16:20, to the Lead; Pool, the graveyard's wights): **every fighter carries a bow and shoots until the enemy is dead or engaged in melee** (then the melee weapon). Note: wights take harm only from magic weapons: whether plain arrows from a plain bow count is to be seen (Player 78).
- *Jeremy* (2026-11-30 16:21, to the Lead; Pool): **Fireball can be cast right by the front line and still catch about three enemies**: aim past the enemies touching the line so the blast misses our members; it isn't only an opening-range spell.
- *Jeremy* (2026-11-30 16:23, to the Lead; ideas Decisions; every Gold Box AD&D game): **everyone who can use a bow carries one, magic ones first**, with arrows; magic bows and arrows are never sold while someone who can use them lacks one (the gear review's keep rule); bows until the enemy is dead or engaged in melee.
- *seen* (Player 78, 2026-11-30, Pool 4:10, p78d1-p78i1): **a Restoration gives back the level, not the XP**: the restored member's XP is set to the level's floor (DURGIN 19,138 -> 18,001 = F5's 18,001), so every drain costs the XP earned since that level: restore at once (Jeremy 16:42) and avoid the hit (Fireball and TURN before contact).
- *seen* (Player 78, 2026-11-30, Pool, p78z1; Talonius' bc-pool EffInvisible *code*, read only): **the camp's CAST list shows only spells usable outside fights** (Invisibility 10' Radius never appears there), and Haste and Bless cast in camp on the square before a fight weren't on anyone when it began (p78s1): buff in round 1. **An invisible figure can't be targeted by a foe without See Invisible** (effect 24).
- *seen* (Player 79, 2026-11-30, Pool, p79c1-p79f1): **a memorized combat-only spell can't be dropped in camp** (it isn't on the camp's CAST list, so no LOSE IT frees its slot): memorize a one-fight spell only for that fight, or it holds the slot until it is cast in a fight.
- *Jeremy* (2026-11-30 19:28, Lead 7): save right before a drain fight (the step before it) and reload the moment a level is drained; don't finish the fight first.
- *seen* (Player 80, 2026-11-30, Pool, p80a7, p80i3): **Invisibility 10' Radius can be cast in camp** (Player 79's line above was the tool misreading the list) **and lasts into the next fight** (the whole party invisible); **a spell or wand aimed at a foe out of reach or sight is lost** when the aim finds no target: wait until they are in range.
- *Jeremy* (2026-12-01 07:15, Lead 7): magic-users move up to bring foes into Fireball range when needed, staying out of melee reach (the spectres fled out of range in p80 try 3).
- *seen* (Player 81, 2026-12-01, Pool, p81a1, p81f1, p81k2): **keep the casters' Magic Missiles for the planned fight** (the walk's bands fought without them: a lair try after kobolds had spent them lost a fighter's levels; with them, two casters put the vampire down in one or two rounds); **Rings of Protection add nothing over magic armour** (DURGIN AC -1 in Plate Mail +2 with or without two rings: give them to members in plain armour or bracers).
- *Jeremy* (2026-12-01 10:58, Lead 7): the front is a military line (no one out alone), but the fighters take the cells that give the most sweep (a fighter's attack per level against foes under 1 HD) whenever they can, without opening the line to the casters.
- *code* + *seen* (Player 82, 2026-12-01, Pool ECL3 block 8 0xA845, p81l1's log): **the City Hall clerk offers at most three open commissions a visit, always from the top of his list** (asking again starts over): later commissions appear only as the earlier ones are reported, so a route that needs a late commission (Pool's Bivant, the Zhentil message) does the earlier areas first.
- *seen* (Player 83, 2026-12-01, Pool 6:28 and 6:1, p83i1, p83j1, p83m1, p83p1): **a caster hit before his turn has no CAST on his menu that round** (the round's order falls to fighting), and a cleric's Hold Person is a delayed cast that a hit breaks: in a fight that touches the party in round 1, the spells that count go first from members out of reach (Fireballs from the back row worked every time; the front clerics' Hold Person often never came).
- *Jeremy* + *seen* (Player 84, 2026-12-01, the kobold throne room's ten losses, the Lead 19:34-20:23): **trash fights take no spells** (an F7 sweeps seven kobolds a round): spells kept for the fight's real threats and the waves to come; a wave fight's cures go between the waves, on the members below half, not on every scratch on the walk in.
- *book* + *seen* (Player 93, Curse's sewers, p93g1 / p93g2): **Hold Person takes humans, demihumans and humanoids only**: seven thrown at otyughs (one square each) did nothing and three members went down; with the beasts left out, the same door won with one member hurt. Clouds and blows for beasts.
- *code* + *seen* (Player 94, Curse's hideout, p94h1): **a memorized spell can't be swapped out in camp: to make room for a pre-fight Haste, plan the slots at the last safe rest** (NESSA's level 3 held Fireball x2 and Hold Person; a patrol drawn to spend one ended without her casting a level-3 spell): memorize the pre-buffs (Haste, Enlarge if known) before the fight that leads to the big one.
- *seen* (Player 95, Curse, p95f1-f5, the black dragons on the road to Hap): **against breath weapons only the toughest fighter closes**: with the thief advancing beside the fighter, a dragon's breath and bites killed one of them in four of five tries; with the fighter alone in front, the five won with nobody down.
- *seen* (Player 95, Curse, Ashabenford): **coins weigh one each: share the purse by Strength** (an 18/00 fighter carries 2,500 platinum at full movement; a cleric with STR 16 drops to movement 3 with 1,000 coins).
- *seen* (Player 97, Curse, the Wizard's Tower's wyverns, p97l1-p97m2): **against save-or-die attacks, ALTER the marching order before the door: the best savers in slots 1-3 (the front row on the combat map), the weakest in 4-6**; five losses with the weak savers in front, a win with nobody down at once after the change.
- *seen* (Player 99, Curse, p99a1 50.8 s and p99a2-a5): **a spell's range counts a diagonal step as a half**: Stinking Cloud (range 3) from 25,11 was refused at 28,13 (3 across, 2 down: 4) and taken at 24,9 from 26,7 (2 and 2: 3). Count the longer side plus half the shorter before placing a caster.
- *seen* (Player 100, Curse, p100t4 vs p100a1): **the Dust of Disappearance covers its user and the members beside him** (fx71; NESSA two squares off got none): use it with the party bunched. Its protection is unproven: GARRET lost 26 HP in rounds 2-4 of p100t4 while carrying it (the code's effect 71 forbids aimed attacks; area spells or something else may still hit: unfilmed).
- *seen* (Player 115, Curse, Voonlar's store): **identify every unknown before selling it**: a plain-named MACE fetched 5,000 (a Mace +3, the cleric's best weapon) and a BANDED MAIL 2,000 (+1); a sale offer far above an item's base price is the tell. A member at the 16-item cap can't be given anything: clear the kit before a long expedition.
- *code* (Combat Chat 99; Pool v1.3 and Curse, AcquireTarget and the free attacks, read only; seen in Player 123's p123c0 and p123d0 traces): **an invisible member (Invisibility, Dust of Disappearance, Blink) can't be picked by a computer's spell or struck by a free attack as he walks off**: the original skips him (in Curse an aim that picks him wastes the caster's aiming); guards still strike him. Make the walker who must pass enemies the invisible one.
- *seen* (Combat Chat 108, Curse; DOSBox holds in check 706's fight, Talonius' Curse RecalcAttacksLeft): **a single magic dart (item type 100, FAELAR's "Dart" +1) throws 14 times in one turn (1d3+1 each) at one target, then it is gone**: ready it for a big target, not a weak one (all 14 go at the first target; the throws left are lost if it falls). QUICK readies it first (it outscores bows).
- *seen* (Combat Chat 108, Curse; DOSBox from c107con4): **once CON items bring a member to 20, the regeneration (effect 62, 1 HP an hour) stays when the items are put away** (its removal adds it again, and gives 1 HP): ready the CON items once, then the slots are free for other items.
- *seen* (Combat Chat 110, Curse; DOSBox, check 706's start with MAGIC ON, Talonius' Curse SelectSpellTarget): **the computer aims a Fireball or a Necklace missile at an enemy standing next to its own side** (the only check is the weighing's saves: each of its side in the area rolls one, and only a failure holds the spell back): in Curse, a party on QUICK with MAGIC ON burns its own front line; keep MAGIC off or the casters on manual when the fighters are in melee. A Necklace missile is 3, 5 or 7 d6 (d3), not the wearer's level.
- *seen* (Combat Chat 111, Curse; DOSBox, Tilverton's patrol with bugbears, Talonius' Curse EffRangerDamageBonus): **a ranger adds his ranger level to every blow against the giant kinds (bugbears, ettins, trolls, ogres, Tyranthraxus: type-flag bit 3)**, bare hands seen, missiles too by the code; put rangers on those, and a paladin never turns undead (only cleric levels give TURN, both games).
- *seen* (Player 133, Silver Blades, the Ruins 2026-12-05): **against enemy clerics with Hold Person, a held member dies to the next blow**: reload when round 1 leaves one held beside a foe; the first holds of your own go on their priests; then kill whatever stands next to the held member.
- *seen* (Player 135, Silver Blades, the Black Circle HQ 2026-12-06): **don't camp beside a re-spawning lair** (the hatchling pool): a REST there drew a fresh band that breathed on the unbuffed, camped party before round 1 and killed the magic-user; rest a few squares off or back at a safe square.
- *seen* (Player 135, Silver Blades, the Black Circle HQ's Inner Sanctum 2026-12-06): **enemy casters at range raise Minor Globes early**, so a Fireball opening on a bunch with several mages is wasted; open with 4th-level-and-up area spells (Ice Storm, Cloudkill) on them instead.
- *seen* (Player 137, Silver Blades, the Temple of Tyr's guard post 2026-12-07): **a big melee band that starts 7-11 squares off in a bunch: fighters on GUARD for round 1, the mage's area spells at range first, Haste after**: 8 displacer beasts and 8 minotaurs fell with nobody down on the first try.
- *seen* (Player 137, Silver Blades, the town's shop 2026-12-07): **sale money comes as platinum and is heavy**: ~150,000 GP of spares became 17,800 platinum that slowed a fighter to movement 3 and blocked every TAKE; pool coins and leave or vault them before walking on.
- *code* + *seen* (Combat Chats 121-122, Curse; Talonius' Curse magic.pas ApplyEffectToTargets and SpellCharmPerson, read only; DOSBox, Dagger Falls' minotaurs, main 212's charm save): **Charm Monsters and Charm Person never take on a large figure** (two-cell icon, or a monster type above 1: the save is forced): Charm Monsters on a minotaur did nothing; spend the charms on man-sized foes (Charm Person on a party member took at once, with the d20 save drawn).
- *seen* (Player 138, Silver Blades, Mine 3 2026-12-07): **a Ring of Protection adds nothing over magic armour** (KELVAN in Plate: AC unchanged); give it to the unarmoured mage, and only one: her second ring of protection didn't stack either.
- *code* + *seen* (Player 138, Silver Blades, the town temple 2026-12-07; Talonius' Silver Blades temple.pas CureWounds, read only): **a feebleminded member (INT and WIS 3) is cured by the temple's HEAL, even at full HP**; Cure Disease and the lesser cures don't touch it.
- *seen* (Player 138, Silver Blades, Mine 5 2026-12-07): **a member at 0 HP and dying keeps the fight open; BANDAGE is on the DONE menu of a member standing next to him** (no cure spell needed; a cure needs touch range anyway).
- *seen* (Combat Chat 125, Curse; DOSBox, Tilverton's patrol, guards poked to level 0): **a human who changed class from fighter keeps sweeping level-0 foes up to the old fighter level once the new class's level passes it** (an ex-fighter 9 at magic-user 10 swept 2, then 3 guards with one attack a round); before that (magic-user 1-9) the old fighter levels give no sweep.
- *seen* + *code* (Player 139, Silver Blades, Mine 10 2026-12-07; Talonius' Silver Blades effhndlr.pas, read only): **against medusae, ready a mirror on everyone who can (it takes the shield's hand: unready the shield first)**; a medusa's gaze is turned back on her by a target carrying the mirror's effect. Without mirrors three tries lost a member to stone each time and one lost five; with them six patrols of four medusae and the breach's eight were won with nobody stoned.
- *seen* + *code* (Player 139, Silver Blades, the town temple 2026-12-07; temple.pas): **the town temple's Stone to Flesh (like its other cures) costs nothing**, so a stoned member after a won fight is cured in town, not reloaded (the reload rule's "affordable temple cure").
- *seen* + *code* (main chat 224, Curse, Yulash 7,13 and 1,11 2026-12-08; Talonius' Curse explore.pas, read only): **a failed PICK is not the end of a lock: step one square away and back and PICK is offered again** (every step resets the door's options; each member in turn rolls a d100 against its own open locks, a non-thief at 0), so a party with a thief rarely needs BASH; and **in Curse a thief's open locks is the record's own figure, 7 over the tables** (DURGIN, a dwarf thief: 79), so the thief opens about four locks in five.
- *seen* + *code* (Combat Chat 132, Curse, the Pit level 2's mounds 2026-12-08; Talonius' Pool v1.3 and Curse combatai.pas, fxengine.pas, read only; check 923): **a QUICK caster whose own begun Fireball catches it loses a second memorized copy ("lost a spell")**: keep QUICK mages out of their own blast squares, or cast area spells by hand.
- *seen* + *code* (Combat Chat 132, Curse, the Pit level 2's slug door 2026-12-08; postcbt.pas, read only; check 920): **once anyone's thrown weapon (or Spiritual Hammer) lands on the field, no item of the event's own treasure counts for experience** (only the monsters' items do): a last dagger thrown can cost the fight's +item bonus.
- *seen* (Player 141, Silver Blades, the Dungeon level 1's door guards 2026-12-08): **a Fireball on enemy casters who stand beside our fighters burns our own**, and BC caster bands' Ice Storms and Lightning land in round 1, before a slow mage acts: Hold Monsters or Haste first, area spells only on bunches clear of the party.
- *seen* + *code* (Combat Chat 133, Curse, the sewers' hungry trolls 2026-12-08; Talonius' Pool v1.3 and Curse EffFlameTongue, EffTrollBurn, read only; check 958): **a troll dropped by a Flame Tongue's blow never gets up** (the blow counts as fire, like a Fireball): give the Flame Tongue to the fighter who finishes trolls; other blows leave it to return in 3d6 rounds.
- *seen* (Player 142, Silver Blades, the Dungeon level 1's door guards 2026-12-08): **a camp Haste hastes the whole party** (one cast, all seven); hasted fighters reached the BC casters behind the ettin line in round 2 and the door was won with none dead, where nine unhasted tries had lost. Each Haste ages the party a year.
- *seen* (Player 142, Silver Blades 2026-12-08): **the game's aim list holds only targets in the spell's range** (Fireball about 7 squares, Hold Person further): a caster out of range can't be picked, so aim an area spell at a nearer foe whose burst reaches the casters, never one beside our own (the burst caught two necromancers from an ettin's square).
- *seen* (Player 142, Silver Blades, level 1's guards: 6 fire giants, 3 BC wizards 2026-12-08): **hold the fire giants first** (Hold Monsters x3), Ice Storm, not Fireball (fire giants shrug it off); three tries that led with Fireball on the wizards were wiped by the giants' blows on held members.
- *code* + *seen* (Player 142, Silver Blades, the Gold Key's four purple worms 2026-12-08; Talonius' Silver Blades EffSwallowWhole, read only): **a purple worm's hit swallows whole on an attack roll of 75 or more: the victim dies at once**, whatever his HP; five wins each lost KELVAN (AC 0, in front) or VALA. Holds (worms save often) and the front rank's AC are the only guards.
- *seen* (Player 142, Silver Blades, the Drider Base's meeting room 2026-12-08): **open on the driders: Death Spell, then Fireball on their cluster** (driders 33 HP; one dropped out of the aim list after the Death Spell, four were at 0 after the Fireball), the clerics' Hold Person on the necromancers: won with none dead after four losses that opened with holds (try log `p142/f_r1_meet_2_0.log`).
- *seen* (Player 143, Silver Blades, the Gold Key's four worms and the seven worms 2026-12-08): **against purple worms, put the low-AC members in front (ALTER ORDER) and the weaker ACs at the back**: the four worms were won on try 2 with none swallowed (Player 142: five wins, each with a fighter swallowed); against seven the back rank was no shelter (tries 1-3 each lost a member, try 4 clean): keep the round-1 restarts and the tries.
- *seen* (Player 143, Silver Blades, the Drider Base 2026-12-08): **never hand loot to a joined NPC**: an NPC's items menu has no TRADE (or SELL), and Sir Deric left at the summoning room with four Bracers he had taken; **save before FIX or REST in a patrolled base** (a patrol broke four of them).
- *code* + *seen* (Combat Chat 136, Curse, the Wizard's Tower wyverns 5.51 4,10, 2026-12-08; Talonius' Curse AiMoveAttack/FinishRound, read only): **a monster that spent its whole turn stuck ("IS GUARDING" after failing to reach anyone) with no enemy beside it holds no guard: stepping up next to it costs no free strike**.
- *code* + *seen* (Combat Chat 137, both games; Talonius' Pool v1.3 and Curse cbtacts.pas, read only; DOSBox, Curse 6.64's stairs, st137d 2026-12-09): **after a blow that kills with attacks left, the AIM menu comes back on the same entry of a list built again**, so the cursor now sits on the figure after the fallen one in distance order, which may be a party member: GARRET's NEXT then landed on a thri-kreen, not the spider the plan meant. Read the panel's name before TARGET.
- *seen* + *code* (Player 144, Silver Blades, the Western Crevasses ECL3 80, 2026-12-09): **the crevasses' wanderers come every few steps and break most rests** (a rest broken 5 times in 6; FIX 6 tries once): after each won fight FIX *and* rest before walking on, or the next band (6 BC lords and 2 wizards once) meets a party without spells; **the BC fight at [192,74] (cluebook 20: 3 BC lords, 3 legionaries, 2 BC and 2 legion wizards) opens with the four casters 11-15 squares off**, out of every spell's aim list: our round-1 spells all fail while their Ice Storms, Lightning Bolts and Hold Monsters land: five losses (buffed, round-1 restarts, casters spread).
- *seen* (Player 145, Silver Blades, the Western Crevasses' BC fight 20, 2026-12-09): **before a set fight, open each caster's camp CAST list**: a rest only relearns what is in memory or queued, and NESSA came to the fight with 20 free slots and no attack spell (five losses blamed on range); a queue not yet learned is lost by a save and reload, so queue and rest in one sitting.
- *code* + *seen* (Player 145, Silver Blades; the reconstruction's combat.pas CombatMenu and effhndlr.pas, read only; fight 20, 2026-12-09): **a caster hit before its turn has no CAST that round**, so the magic-user stands back or acts early; **Globe of Invulnerability cancels every spell of level 4 or lower on its wearer for 1 round a level**: cast it last in camp before the step into a fight against Ice Storms and Lightning Bolts (NESSA ended three fights at full HP under it).
- *seen* (Player 146, Silver Blades, the Western Crevasses' fights 20 and 21, 2026-12-09): **the clerics' Hold Person on the melee (BC lords, legionaries) beat Hold Person on the wizards** (fight 20: four wins in six against three in nine), and **when a set fight chains into a second one with no camp between, hold the last foes and heal before finishing the first**: with every free foe held, everyone guarding brings CONTINUE BATTLE; YES gives the clerics more rounds for Heals and Cures (fight 21's A, four rounds).
- *code* + *seen* (Combat Chat 140, Curse, 5.53's main force of drow, DOSBox held at draw 170, 2026-12-09; Talonius' Curse fxengine.pas FindCreatureAtCell, read only): **against magic-resistant foes, aim a Stinking Cloud where all four squares are open floor**: with its S square on a wall, the figure on the aimed corner resists by the party's first member's level (a cleric first: nearly always resists), not the caster's (SE wall: the S square's figure; E wall: the SE square's); a sickened caster also loses the spell it was casting, an unaffected one casts it.
- *code* + *seen* (Combat Chat 140, Curse, 5.53's owl bears, DOSBox run tc140a at draw 199, 2026-12-09; Talonius' Curse cbtacts.pas AttackHug, read only): **don't walk a fighter up to a guarding owl bear when it should go on past**: a claw roll of 18 or more hugs, and the hugged figure loses the rest of its movement there (its blows stay) until the bear's next turn; step up last, or attack from where the move ends.
- *seen* (Player 147, Silver Blades, the Western Crevasses' fight 21, 2026-12-09): **Heal and the Cures are touch spells: in a heal round the wounded must stand next to the cleric** (on AIM, NEXT lights only members in reach and TARGET shows only there; four tries' heal rounds healed nobody until the wounded walked to the healer). Close up on the cleric first, then cast.
- *seen* (Player 147, Silver Blades, fight 21's B: 3 BC lords, 2 legionaries, BC and legion wizards, 2026-12-09): **a two-fight chain is won by what is left after the first**: tries with 2-3 members down after A all wiped in B; the win (try 16) came with five up after A. Also: the wizards left KELVAN feebleminded (INT and WIS 3), which neither Dispel Magic nor Heal nor the town temple cured.
- *seen* (Player 152, Silver Blades, the Eastern Crevasses after Oswulf, 2026-12-11): **where rests are broken most of the time, walking on with spent spells after a won wanderer costs members in the next ordinary fight (cloud giants, mastodons): refill first, even at the price of interrupted rests; the castle guards' band is the one that kills (5 of 7 meetings cost a cleric or two)**.
- *code* + *seen* (Player 156, Silver Blades, Sargatha's ambush in the Sanctum, 2026-12-11): **indoors (3D areas) Fireball and Delayed Blast Fireball reach 3 squares from the centre (2 outdoors)** (Talonius' rebuild, the Fireball routine): with the foes in contact there is no safe centre, and a blast aimed 2 squares clear burnt four of ours (films d2, d3); hold and strike instead.
- *code* + *seen* (Player 156, Silver Blades, the same fight): **a held member dies to the next blow, and only Dispel Magic frees one** (no Remove Paralysis in this game; 50% + 5% per level above the holder's, first target only); **Bless and WIS don't help saves against Hold Person; Protection from Evil (+2 against evil casters), Prayer and protection rings/cloaks do**; a charmed member (Sargatha's Charm Person) fights on for the foes until dispelled or down.
- *code* + *seen* (Player 157, Silver Blades, the Golden Warrior in the Sanctum, 2026-12-12): **a member still dying when the party wins becomes unconscious, not dead** (the after-battle results; the dying bleed to death only while the fight goes on, dead past 9 below 0): count only the dead (status 6) when deciding to reload, and finish a won fight fast rather than tend the dying in it.
- *book* (Silver Blades Journal pp.21-24, through the Lead 08:02, Player 159, 2026-12-12): **cast buffs for timing**: Bless doesn't affect members standing next to monsters when it is cast (cast it before the fight); Haste is short, cast it when a fight is imminent; Prayer before combat; Invisibility ends when that member attacks or casts.
- *code* + *seen* (Player 159, Silver Blades, the Golden Warrior in the Sanctum, the Lead's find 07:27): **buff durations are game minutes and an indoor step costs 10** (fxengine AddEffect; magic.pas CalcSpellDuration: Bless 6, Prayer and Minor Globe 1/level, Haste 3+1/level, cleric Protection from Evil 3/level). Buffs cast at (2,9) (15:47) were gone at (7,1) (18:17, film g27): every earlier try fought unbuffed. Cast them on the square before the fight (g28: all four Banite priests held in round 1).
- *code* (Player 159, Silver Blades, the same fight): **a Ring of Protection adds nothing under magic body armour, and only the best ring counts** (charhlp RecalcStats / AddItemArmorAdjust: magic body armour zeroes the ring part); a cloak (Displacement +2) adds to AC and stacks with magic armour.
- *seen* (Player 159, Silver Blades, the Golden Warrior, 2026-12-12; the Lead's Silence test): **Silence 15' cast on our own DURGIN (a dwarf) beside a Banite priest silenced nobody in three fights** (g30-g32; no figure ever carried effect 21, watched every second in g31-g32): the code rolls a save for each target, and a dwarf's CON bonus saves most of the time. The Journal's "and all adjacent" stays unproven: test it on a member with poor saves, or cast it on the foe caster.
- *code* + *seen* (Combat Chat 152, Pool and Curse; Talonius' Pool v1.3 and Curse fxengine.pas round-end handlers; DOSBox ma152a, 3.18's cultists): **a Spiritual Hammer thrown from range is lost, but the caster gets a new one at the end of every round while the spell lasts** (1 round a level): a cleric with the hammer can throw it every round at anyone within 3 squares; to stop it, drop the cleric (in Curse the hammer goes when its holder falls).
- *code* + *seen* (Player 161, Silver Blades, the Dreadlord's fight, ECL3 99 (2,4), 2026-12-12; the Lead 13:44 from the rebuild): **against casting giants, spread the damage: a giant that takes any damage before its turn can't cast that round**; each round put some damage on as many untouched giants as possible (the blast at once on the biggest group, wands on others, Magic Missiles on untouched ones, a Hasted fighter's second blow on a second giant). Won on the third try after eight losses with damage focused.
- *seen* (Player 161, Silver Blades, the Vault of the Soul, 12 iron golems + 6 medusae, 2026-12-12): **kill the medusae first with Death Spell, Magic Missiles and Ice Storm (gone by round 2), then lightning on the golems; keep the clerics and the low-HP fighter out of the golems' reach** (two wins lost a cleric at AC -2 with a mirror and a 59-HP fighter; with the cleric's shield back, the three on guard and a cleric healing the member missing most, the next try was clean).
- *code* + *seen* (Coach 2, 2026-12-12; the rebuilds' camp rest loop, Pools and Silver Blades; the lab `player_lab/coach2`, and Player 153's `rr2.sh`): **rest only the time the spells need: a rest is rolled for a wanderer once every <period> 5-minute steps at the area's chance, so a longer rest breaks more** (the game's own REST TIME, never a day added; Silver Blades' 7:30 and 11:15 rests took seconds of real time). Where a rest breaks twice on one square, move: each area's script sets the numbers square by square (`player_lab/shared/restmap.py`).
- *code* + *seen* (Combat Chat 153, Pool and Curse; both rebuilds' TriggerEffect and PutOutOfPlayWithStatus; check 801, 3.16's mounds): **a Prayer (or Protection 10', Silence 15') aura stops reaching anyone the moment its carrier falls** (a fallen figure leaves the arena): keep the praying cleric standing, out of the front line, or the whole party loses its +1 at once.
- *code* + *seen* (main chat 255, Silver Blades; Talonius' Silver Blades classcal.pas RecalcSaves, DURGIN after ADD CURSE in DOSBox): **every Silver Blades thief, single- or multi-class, saves at least as a level-18 magic-user (10 7 5 9 6)**: the save pass reads a row before the thief's table; a fighter / thief or a thief in the front rank fares far better against spells, breath and paralysis than the tables suggest (the Lead may yet rule it an original bug, fixed in play).
- *seen* + *code* (main chat 256, Silver Blades, save E in DOSBox; Talonius' Silver Blades camp.pas CampFixMenu and fxengine.pas RestoreHitPoints): **camp FIX wakes an unconscious member and heals the whole party at once when the clerics' slots cover it** (save E: TOMAS at 0 HP and ALWYN at 5 back to full, 21 h 45 of rest from ALWYN's slots), unlike Curse's FIX, which leaves the downed member UNCONSCIOUS; **New Verdigris' 14,7 rested 27 days with no wanderer** (a safe camp square).
- (Pools) *seen* (Player 166, 2026-12-13): **some spells open their AIM on the caster's next action** (Cone of Cold, Blade Barrier, once a Cure and a Destruction), others at once (Delayed Blast, Heal, the clerics' Hold Person): count the gap in round-1 plans; a hit in between loses the spell. Touch cures: NEXT/PREV cycle only foes and the caster; reach a member with MANUAL and the cursor keys. **Haste ages its targets a year in a fight too.**
- *code* + *seen* (Combat Chat 155, Pool and Curse; both rebuilds' RollSavingThrow condition-12 list, EffPrayer, read only; DOSBox tt11111111, Curse 6.66's collapsing doorway): **a Prayer still running helps the saves against a script's trap damage too (+1 to each member who carries it), and Blind costs 4 there**: cast Prayer (and cure blindness) before stepping onto a known trap square; blind ALWYN with Prayer rolled 12 against 9 and took nothing.
- (Silver Blades) *code* + *seen* (main chat 257, save E in DOSBox at New Verdigris 14,7; ECL1.16's camp handler 9D0D and 9D4A; Talonius' Silver Blades gametime.pas CampRest, read only): **while New Verdigris' assassins' flag is set ([4A2C] 1), a camp rest there is checked every 50 ticks (250 minutes) at 48% and an interruption drops five red-robed assassins on the party**; each won fight clears the flag 9 times in 10 (a 30% check every 96 ticks when [4A2D] is set instead). Rest after clearing it, or rest only as long as the spells need.
- (Pools) *seen* (Player 209, Moander's Ear, 2026-12-15): **a Bit o' Moander's turn kills one member at AC 6** (141 HP gone in one turn), and a far Bit charges into reach in round 1: never enter Moander's set fights with the party bare; take the cult's armour (humans: Hold Person and strike the held) first.
- (Gold Box) *code* + *seen* (Player 224, Pools' Moander's Heart, 2026-12-16): **read a boss's immunities (the monster's effect list) before blaming the dice**: a foe 'taking no damage' was immune to weapons under +2 and a cleric was striking with a plain mace; the party carried unused +3/+4 weapons. Kit check before a set fight: every melee weapon's plus against the foes' immunities.
- (Gold Box) *seen* (Player 225, Pools' Limbo storage, 2026-12-16): **a shared storage pool keeps older items ahead of yours**: take back by position after reading the whole list, never "the first N"; the list's last page shows the last 22, not the next 22.
- (Gold Box) *seen* (Player 228, Pools' Cave of the Beholder, 2026-12-16): **melee a beholder, don't cast at it**: five beholders shrugged off Harm, Slay Living, Magic Missile, Disintegrate and Power Word Kill, but three members touching its 2x2 body kill 75 HP in two rounds; its Fear ray sends a member off alone, where the next rays kill him; TURN works on a death tyrant.
- (Gold Box) *code* + *seen* (Player 236, Pools' finale, 2026-12-16): **a mass of dracoliches is beaten by cold protection, not by spells**: DBF, Meteor Swarm, Cone and TURN did nothing to them (C29 clerics), their breath took KELVAN 122 -> 0 and TOMAS 89 -> 4 in one foes' turn before contact, while NESSA (Fire Shield HOT + Minor Globe) was untouched in three tries: memorize Resist Cold (cleric 1) for everyone at the last rest before a set fight with them.
- (Gold Box) *code* (Player 236, Pools block 73 8A8D, Talonius' Pools VM read only: [0011] is the facing / 2 in a dungeon): **a square script can test the party's facing**: the bell's defenders come only on a N or W step; E and S steps never call them, so pacing E/W between an id-10 square and its E neighbour runs the clock out for free.
- (Gold Box) *code* + *seen* (Player 237, Pools' finale, 2026-12-16; Talonius' Pools EffDragonBreath, read only): **cold protection alone doesn't hold a breath mass**: a breath is a cone (3 rays, reach 7; lightning a 9-square path) for the breather's own max HP, halved by a save, Resist Cold halving cold again (+3 to the save); five to seven dracoliches still took 1-4 members in their first turns, Resist Cold on all six. **A breath is refused when any non-foe of the breather stands in its cone**: so a fighter in among them should shield the members behind him (*code* only: closing in didn't save a soft member in two tries). Correction to Player 236's line above.
- Gateway, the bandits (Yartar): Sleep slept three bandits in one cast, the front killed the sleepers; Sleep's reach is shorter than the street: wait for the foes to close (or aim by hand) rather than cast at the farthest square. *seen* (Player 239)
- Gateway, ankhegs on the river bank (Player 240, 2026-12-16, *seen*): they sit 6-7 squares off (across water) and bite for up to 17: ready the fighters' long bows (unready sword and shield first) and shoot, rather than walk the front into them; FLEE fails 35% of the time.
- *code* (Coach 16; Talonius' Curse and Pools rebuilds, the area target list; numbers from each game's own spell table): an area spell's radius is the low 3 bits of its target type: Sleep is radius 1 (a 3x3 round the aimed square) in Pools and Gateway, Fireball 3, Ice Storm 2. In Curse-engine games (Gateway) a spell's reach is base + per-level x caster level with no divisor: Gateway's Sleep 3 + 4 a level (11 at magic-user 2). Aim Sleep on the knot's centre, not near it.
- Gateway, trolls in Nesme's ruins (Player 241, 2026-12-16, *seen*): two trolls (36 HP, AC 4) put a level-2 front at AC -1 down in three rounds (28 HP gone in one round; stepping away from one drew a free attack): not a level-2 fight; Sleep and Bless don't change it. Barbarians in the same town: one Sleep on the knot's middle slept all four.
- *seen* (Player 242, Gateway, Nesme's Banite temple): Gateway's Sleep spares the party: aim it at the foe line touching your front (MANUAL cursor onto the cell that puts most foes in the 3x3) and it took 4/5, 4/4 and ~10/11 with our members inside the square untouched.
- *seen* (Player 243, Gateway, Nesme's weapon shop): unidentified magic armour and weapons look plain (CHAIN MAIL, MACE); a shop's SELL offer far above the kind's price (1,750, 750; a ring 15,000) means magic: answer NO, ID it (200 gp), then decide; I sold two before reading the offers.
- *seen* (Player 243, Gateway, ankhegs on the river): FLEE works about two times in three; an NPC (Krevish) acts on his own and walks up to a foe the party can't see (trees), and an ankheg kills him: flee the river wanderers when the NPC is the one exposed; never camp on the river.
- *seen* (Player 244, Gateway, Silverymoon's orcs (5,0)): Gateway's Sleep **did** take a party member once: Anna, standing next to the orcs inside the 3x3, showed (ASLEEP) in the AIM panel after our own Sleep (Player 242's line says it spares the party: seen once each way; aim so no member is in the 3x3 until a second look settles it).
- *seen* (Player 244, Gateway, Silverymoon's trolls): two trolls (36 HP, AC 4) beaten at level 2-3 with nobody down: one front column, everyone (MM, darts, melee) on the same troll; a standing troll barely regenerated (+3 once in five rounds); stand a member on each fallen troll's square, then CONTINUE BATTLE? NO ends it as a win (603 XP each).
- Gateway, Everlund's stable (D9): 3 owlbears (28 HP, AC 5) against an AC -1 front held at a corner: Bless, both Magic Missiles on one owlbear, the front attacks the lowest it can reach: won with nobody below two-thirds HP; at AC -1 the owlbears rarely hit, so the cluebook's 'GUARD and stand' is enough without Stinking Cloud (*seen*, Player 245, 2026-12-16).
- *seen* (Player 246, Gateway, Everlund and Yartar): Hold Person is a delayed cast whose aim appears when it fires; from 7-9 squares the aim had no TARGET (out of range) three times and ABORT lost the spell; from ~5 squares it held 3 of 4 men, and a HELD man dies to one blow. Cast it only when the men are within ~5 squares, or move the cleric up first (end the move with Return: Escape undoes it).
- *seen* (Player 246, Gateway, Everlund's whip man and Amanitas): owlbears hug the member at the end of the front line (a cleric there went 26 -> 3, Krevish to 0): put the clerics behind the line, not beside it.
- *seen* (Player 247, Gateway, the Kraken complex): Sleep's 3x3 aimed by MANUAL square (not on a foe) took 3-6 men a cast in five fights without touching a member; fix the cursor's square from our own members on the screen, then count. Stinking Cloud's aim offered only EXIT 3-4 squares away (short reach): cast it from close or keep it.
- *seen* (Player 247, Gateway, the Kraken squid tank): 4 giant squid (40 HP each) fell in 4 rounds to two Magic Missiles and an AC -1/-2 front of four, nobody down; the tank fight is a plain melee for a level 3-4 party.
- Gateway: manticore tail spikes hit a magic-user at 10 squares in round 1 (Missile Toe 18 -> 6, Neverwinter's NE garden): put the casters behind a wall or out of the line before the manticores act, not just apart (*seen*, Player 248, 2026-12-16).
- Gateway, Neverwinter: camping in the streets is refused ('GUARDS TELL YOU TO MOVE ALONG'), the Warm Water Way inn's rest is interrupted by a fight, and a garden's rest brings the garden's next fight; heal at the Neverwinter Inn (1 pp) between garden fights (*code* ECL3.6 83D6 and *seen*, Player 249, 2026-12-16).
- Gateway: the clerics on QUICK TURN undead on their own; against weak undead (skeletal fighters, zombies, ghouls) leave them on QUICK and spend the magic-users on the casters behind (Port Llast's ship: three fights, nobody down). *seen* (Player 250, the Gallant Prince)
- Gateway: check every member's XP against the class tables at each town with a trainer, not only the one named: Sir was a level due (paladin 4 at 12,001) and the clerics 58 XP short of cleric 5, which two street stirge fights closed (*seen*, Player 251, Neverwinter).
- *seen* (Player 252, Gateway's Hosttower statuette room): a party left on QUICK wins plain brawls (pirates, owlbears, manticores, scrags), but loses where an enemy caster acts before round 1's first turn (a Lightning Bolt into our line): check the party's QUICK state at the door and play such fights' round 1 by hand.
- *seen* (Player 253, Gateway's Hosttower statuette room): by hand, the clerics' Hold Person on the enemy casters and the front's focus on the awake won at try 1 with nobody down where QUICK lost twice; a back-rank magic-user's Stinking Cloud was refused for want of a line past our own front (lost on EXIT): give it a flank square, or move first; a held foe is killed by stepping into it.
- *seen* (Player 254, Gateway's Tuern): random bands can outclass the set rooms: 4 Northmen (40 HP, battle axes) cost 1-4 members knocked out on QUICK and killed a fighter once, while the rooms (margoyles, scrags, salamanders, efreeti, fire giants) went cleanly. Rest in a cleared room square or an inn, never the street (street rests drew a band twice in a row), and walk the streets only at full HP.
- *seen* (Player 254, Gateway): a member put on QUICK in one fight is still on QUICK when the next fight opens, so a fight planned by hand runs on QUICK before any turn is offered (the fire giants: twice). Turn QUICK off before the door of a fight you mean to play by hand.
- *code* (Player 255, Gateway's Kraken island, ECL4 block 13): an alarm can start a clock that moves the objective (the pearl chest's procession, specials 121-127); read the block for what rings it (here: attacking the ondbey guards, the doorway guards, zone-2 'Kraken guards' bands) and keep it silent until you stand where the objective waits.
- *seen* (Player 256, Gateway's Kraken island): on a wandering-band square a failed FLEE ('unable to escape') starts the fight at the next key with the party as it stands, QUICK included; with a party left on QUICK, take it off before that key, or answer ATTACK instead of trying to flee when the party is weak (two wipes).
- *seen* (Player 256, Gateway's Kraken island zone 1): a 'KRAKEN ATTACK' band there destroyed a full party of level 4-5; plan routes around a zone whose band is a party-killer (walk.py --avoid), even when it costs steps.
- *seen* (Player 257, Gateway's overland): ABORT SPELL at an aim loses the spell; in an open-field band that starts beyond spell range, the casters GUARD (or DELAY) until the knot is in range rather than open an aim with no target (six ettins: two Fireballs and a Stinking Cloud lost, Amber killed).
- *seen* (Player 257, Gateway's Neverwinter): scribing marks (MAGIC, SCRIBE) last only while the camp stays open: mark and REST in the same camp where rest is allowed (an inn), or the marks are lost.
- *code* (Player 258, Gateway's overland; the game's spell table via tactics.spell_range): a spell's range is its table entry (base + per level): Fireball 15 squares for a magic-user 5, Lightning Bolt 9, Stinking Cloud 3, Haste 6 (radius 2: a 7-member knot in one cast), Magic Missile 26: measure the band's distance before round 1 and guard until it is inside.
- *seen* (Player 258, Gateway's overland ettins): five ettins (46 HP) beaten with nobody down by Haste from a scroll on the knot in round 1, two Fireballs as they bunched, then the hasted front; a scroll must be READYed before USE offers its spells.
- *seen* (Combat 176, DOSBox: Silver Blades' commander fight and Curse's Tyranthraxus): in Curse and Silver Blades (not Pool) a party member on QUICK spends its turn bandaging the first dying member, so a QUICK party saves its fallen from bleeding out; in Pool bandage by hand.
- *seen* (Combat 176, DOSBox, Curse's Tyranthraxus): a Ring of Invisibility's wearer is invisible from each round's start until it attacks (bandaging keeps it), but a monster standing next to it can still strike it and area spells still hit it: keep the wearer out of reach rather than trusting the ring.
- *seen* (Player 259, Gateway's Loudwater, DOSBox): the street ambushes (4-5 Zhentil fighters + a chained manticore) open with the band bunched 5-8 squares off: both magic-users' Fireballs in round 1 (none of ours within 2) leave 3-15 HP each; Bless, a Hold Person, MMs on the manticore and the fighters finish it in two rounds; rest between ambushes (the inn is a tavern-door away).
- *seen* (Coach 20, Gateway in DOSBox, coach3 slot F = Player 257's inn save): coins weigh 1 each and a member's ENCUMBRANCE past his strength's allowance cuts MOVEMENT (Missile Toe 2,250 with 1,693 silver: move 3; the game stops a member at allowance + 1,500); carry platinum, gems and jewelry, leave copper and silver, or the whole party fights at move 3.
- *code* + *seen* (Player 260, Gateway's Loudwater, ECL3 15 and DOSBox twice): **don't win all six street ambushes before the bridge**: they count 25 guards and 6 manticores against a force of 22 + 5, the bridge's sums wrap and it loads 26 manticores; leave the 5-guard ambush (6,1) undone and the bridge is 2 guards with Vaalgamon riding off. The bridge itself is optional (the Llorkh gate lets the party out).
- *seen* (Player 260, Gateway, Loudwater's shop and Llorkh's streets): a SILVER MIRROR takes a hand (no READY beside a two-handed staff): READY mirrors at the gazer's door, not on the road. Llorkh's Zhentil patrols (6) carry long bows: two Fireballs leave them at 19/34 and their arrows find the magic-users; follow at once with Hold Person on the knot and Stinking Cloud.
- *seen* + *code* (Player 261, Gateway's Llorkh, ECL5 16 value 24 and DOSBox twice): **Llorkh's taverns ((14,1), (1,8), (6,8), (1,9), (5,9)) are trapdoors to the arena: even LEAVE drops the party.** Route round them (tw.py `--avoid`) until the party is rested, memorized and saved for the arena
- *seen* (Player 261, Gateway, Llorkh's castle): in Gateway BLESS, PRAYER and CURE LIGHT WOUNDS have a casting time (the aim opens at the caster's next turn); a cleric whose aim is pending shows no CAST until it lands. Cast the cures a turn early, and keep the Fireball's centre where the caster can see it (a wall refused one, the spell lost)
- *seen* (Player 262, Gateway's arena beneath Llorkh, 2026-12-17): **the three arena fights (4 ogres, 4 hell hounds, 4 griffons) start 6-8 squares off, bunched**: two Sleeps take all four ogres; Stinking Cloud's range is 3, so it waits for the hounds to close (MMs meanwhile); two Fireballs at the griffons' knot. **After the cells the game lets the party ENCAMP and rest before every later fight** (cell, corridor, handlers' room). **The commander's room places his 3 fighters and 3 griffons in among the party** (no Fireball: ours within 2): both clerics' Hold Person on the men and six MMs at the commander won it, nobody down. Freed ogres and hell hound fight beside the party against the 8 griffons (two Fireballs, won in one call).
- Gateway: an interrupted overland rest restores nothing: a wandering band met mid-rest finds the casters as spent as before; rest only after the band's square is past, and save before the walk (*seen*, Player 263, 5 ettins at (40,21)).
- *code* (Silver Blades' rebuild, ShareMoney, read only; seen on Gateway, Coaches 20-21): SHARE hands each member jewelry down to copper up to his carry limit (allowance + 1,500), so a pile with copper or silver leaves the party slowed to move 3; take small coins by TAKE -> MONEY only up to each member's allowance (take.py does this on Gateway).
- *seen* (Player 264, Gateway's Star Mounts, HELP BIRD, 2026-12-17): **the 3 giant snakes' bite is poison**: a fighter at full HP (Hal, 76) fell to dying in five turns, a cleric 49 -> 6; kill the snakes before contact (Fireball while they are bunched and away from ours, Magic Missiles). **The 2 shambling mounds: AC -4, Fireball does nothing, weapons barely scratch them** (44/46 after 21 turns of QUICK melee); Magic Missiles killed one and left the other at 6. QUICK fighters charge one by one into both kinds: hold the line by the casters instead.
- *seen* (Player 265, Gateway, Loudwater's inn, 2026-12-17): **a memorized spell can be swapped without casting it**: camp MAGIC CAST of a spell the camp can't cast asks 'LOSE IT? YES NO' (YES spends it); then MEMORIZE shows the re-memorize queue, 'MEMORIZE THESE SPELLS?' NO drops it and the slots take new picks before the rest (Hold Person -> Slow Poison, Sleep -> MM). Without the NO, the rest brings the old spells back.
- *seen* (Player 265, Gateway's Star Mounts, 2026-12-17): **a shambling mound swallows a member in its reach** (the panel: 'SWALLOWING'): 13-25 HP a round to him until it dies; the swallowed one keeps only AIM/USE/GUARD (no MOVE) and still strikes it by AIM, TARGET. Kill the mounds by MMs from range; in melee, every hand on the one holding a member, and cure him each round.
- *seen* (Player 266, Gateway's Star Mounts, 2026-12-17): **Stinking Cloud's reach is short (about 3 squares)**: cast at a foe 6 away it was refused and the spell spent; walk the caster in first (MOVE, then Enter keeps the move: **on Gateway, Escape in MOVE puts the member back** where his turn began).
- *seen* (Player 266, Gateway, 2026-12-17): **a fighter can't READY or USE a wand** (Wand of Ice Storm: nothing happens); wands go to a magic-user.
- *seen* (Player 266, Gateway's Star Mounts, 2026-12-17): **the HELP BIRD set-up varies**: in one try the mounds reached the line before the snakes; a mound held a fighter ('(IMMOBILE)', about 11 a round) and AC -4 turned three swings in four, so CLW (1d8) could not keep up: kill or disable the mounds at range before they close.
- *Jeremy* (2026-12-17, Gateway's Star Mounts): **Stinking Cloud: check the range before casting** (short, about 3 squares: AIM first, move the caster in if needed). A foe that saves still coughs and its AC is lowered; a second cloud on it makes it save again. Failed save: helpless, one hit kills.
- *Jeremy* (08:5x through the Lead, Gateway, 2026-12-17): **Stinking Cloud in every fight:** AIM first to check its short range (about 3 squares), out of range move the caster in, never spend it on a target that can step out first; a foe that saves and only coughs still has its AC lowered (worth it on any tough melee foe); a second cloud makes the foe save again (both mages' clouds on a mound that saved).
- *seen* (Player 267, Gateway, Ceptienne's room 125, 2026-12-17): **her room starts the foes among the party** (the medusa and Ceptienne next to our front): no Fireball there; Hold Person on Ceptienne (a cleric's, round 1) held her and the fighters finished her held.
- *code* (Gateway, ECL6 21 0x8489; Player 268): Ascore's clifftop square adds 12 hours before it checks daylight (7..18): step onto it in the evening or night (19:00-06:59), or it answers 'in the darkness' and turns you back.
- *seen* (Player 269, Gateway, Ascore's mirror rooms and the dark room, 2026-12-17): **Ascore's mummies and skeletons fall to TURN**: two clerics' turns in round 1 destroyed whole groups (one turn took 3 mummies and 3 skeletons); spells barely needed.
- *seen* (Player 269, Gateway, Ascore's mummies' chest (8,13), ECL6 20 0x8663, 2026-12-17): **with no thief, DISARM a trapped chest anyway**: the WHO takes any fit member (a DEX 18 paladin did it first try); BASH there only hurts and never opens it. The find paid 914 XP each: **Gateway gives XP for treasure**.
- *code* (Gateway, ECL6 27, Player 269): **the finale maze is a chain of no-rest combats**: goblins, 4 trolls + 3 ettins, 4 commanders + 2 Kraken mages + 8 mounds, then Vaalgamon with 4 + 4 + 8; the way out of each combat picks the next, and the ending follows Vaalgamon's combat whether he died or not (the Cluebook's 'run through').
- *seen* (Player 270, Gateway, Central Ascore): a wand is USEd only when readied, and readies only with both hands free (a quarter staff or a readied scroll blocks it).
- *seen* (Player 270, Gateway): the Wand of Ice Storm's area is wider than 3x3: aimed two squares from the front rank it hit our two fighters (~20 each). Aim three or more squares clear.
- *seen* (Player 270, Gateway, Central Ascore's maze): the front-rank corner square where a corridor bends takes blows from three squares; put the toughest (or an NPC) in the marching-order slot that starts there, never a cleric.
- *seen* + *code* (Combat Chat 177, Silver Blades, DOSBox traces): **Feeblemind (the headquarters' necromancers) spares fighters and thieves outright, and hits clerics hardest (save -1) and rangers of level 9 and up harder than lower ones**; it leaves INT and WIS at 3 until Heal. Boots of Speed make the bearer's AC 2 better when struck; the Stone of Good Luck adds 1 to every save; a Sword of Giant Slaying does 6d6 + Strength to giants, and a ranger adds his level against giants.
- *seen* + *code* (Combat Chat 177, Silver Blades, GAME.OVR 0xE471, DOSBox): **a member on QUICK keeps a readied shield**: the computer never picks a two-handed weapon for him, so a ranger's Halberd in the pack stays there; READY it by hand if you want it.
- *seen* (Player 271, Gateway, Central Ascore's maze): **the maze's map edge is no way out while a foe stands**: a member stepping off the top row just ends his turn (combat 2's regenerated troll, Vaalgamon's fight); with every foe down (dying ones too) one member off the north edge ends the fight. Kill the trolls and run the fastest member to the edge at once, before the downed trolls stand again (~3 rounds).
- *seen* (Player 271, Gateway, Central Ascore): **Kraken mages and Vaalgamon cast from 15-20 squares, from out of our sight**, before the first member's turn: round 1 of Vaalgamon's fight took four members to 10-14 HP. The party can't answer at that range (Ice Storm's wand reaches ~6-7, Hold Person less, the necklace ~10): this finale is for a stronger party (trained, the 4th-level spells), not a stand at the corridor.
- *seen* (Player 271, Gateway): **BANDAGE works from two squares away** (a dying member to unconscious, safe); a paladin's HEAL on the after-fight treasure screen (VIEW -> HEAL) is the only healing between the maze's combats.
- *seen* + *code* (Combat Chat 178, Silver Blades, DOSBox: the Well's hatchlings; Talonius' Silver effhndlr.pas EffImmuneBreath, read only): **Silver's red dragons are immune to breath, not to fire: a Fireball kills the Well's RED HATCHLINGs (11 HP each on VETERAN) in one cast**; only the fire giants (effect 93) shrug fire off. Keep the party out of the blast: it burns ours too.
- *code* (Strategist 1, 2026-12-18, Talonius' Curse reconstruction gdconsts.pas spellProperties and cbtacts.pas CastSpellCombat, read only; Treasures **not checked**): **a spell's delay is its casting time div 3**: delay 0 (goes off on the caster's turn): Magic Missile, Stinking Cloud, Sleep, Charm Person, the MU's 1st-level buffs, Spiritual Hammer, Mirror Image; delay 1: Hold Person (both classes), Silence 15', Fireball, Lightning Bolt, Haste, Slow, MU Dispel, Ice Storm, Minor Globe, Hold Monsters, Cone of Cold, Cloudkill; delay 2: Prayer, the cleric's Dispel Magic, Cure Serious, Flame Strike; delay 3: Bless. Against a knot of enemy casters, round 1 belongs to the delay-0 list.
- *code* (Strategist 1, 2026-12-18, the same, effhndlr.pas, read only): **Protection from Evil adds 2 to every save against an evil caster's spell** (and takes 2 from an evil attacker's hit): with Prayer (+1) it is the cheapest doorstep answer to enemy Hold Person and Lightning Bolt (a save halves the bolt). **Minor Globe cancels every spell below 4th level on its bearer, friendly ones too**: cast PfE, Prayer and cures' targets first, the globe last; Cure Serious (4th) still reaches him.
- *Jeremy* + *seen* (Strategist 2, 2026-12-18, Treasures' Longsaddle and Triboar fields, `player_lab/p308-p311` maps; Jeremy's Legson's catch through the Lead): **an enemy knot in contact with our line usually still has a safe Fireball aim on its far side or an empty square at its end** (dx²+dy² ≤ 10 indoors): four of four fields had one (the ettin room and Legson's (23,11), the ranch house (31,15)/(32,14), Triboar's east knot (28,16)). Work out the squares (`~/gbr/strat_lab/fbaim.py` on a map's TERRAIN block) before ruling a Fireball out, then keep everyone out of the blast until it goes off.
- *seen* (Strategist 2, 2026-12-18, Harpell's mansion, Player 312's dumps): **Treasures' camp Prayer and Bless are still on all seven at round 1** when the fight starts on the next square: cast them at the door, not in round 1 (Bless is a delayed cast in Treasures too).
- *seen* (Player 312, 2026-12-18, Treasures' Longsaddle: the ettin room, Legson's ranch, the ranch house): **two Fireballs at an EMPTY square beside the enemy casters' row, both MUs in round 1, after PfE + Bless + Prayer at the door** won three fights that had cost 8 losses (Legson's: 4 Banites and 2 KMs dead before their holds landed); a mixed room where no aim square misses ours (the Big Star barn) is the case this doesn't cover: two losses there to Hold Person on a member beside a Kraken master.
- *seen* (Player 314, 2026-12-18, Treasures' Big Star barn, `player_lab/p314/bigstar_scr.log`): **a charmed fighter strikes our dying members** (HAL took SNOOZELEAF from 31 to dying in two blows, no foe standing): against charm casters, check each member's side after every enemy turn; a caster's Hold on him first (it goes off this round), then a cleric's Dispel (aimed when it goes off) frees him, and BANDAGE the dying meanwhile.
- *seen* (Player 316, 2026-12-18, Treasures' Triboar Waterbaron, `player_lab/p316/wb/wb3_scr.log` lines 250-253): **never strike a foe under Fire Shield (fx 112 on the driders) in melee**: SIR's 15-point blow killed the drider and he took 34 + 30 "from MAGIC" back (37 HP: dead). Kill it from range (wands, Cone, Fireball) or leave it last; a fight tool's MELEE picks it once the held foes are dead, so take the fighters off MELEE (GUARD) when only shielded foes are left.
- *seen* (Player 316, 2026-12-18, the same fight, lines 255-260): **in a walled room a Lightning Bolt bounces onto its own caster too** (drider J took 31 from its own bolt and died) and hits a member twice (MT 15, then 31): a magic-user under ~30 HP must stand out of every live bolt-caster's line or be cured first. Also: **a wand won't READY beside a two-handed weapon** (MT's Quarter Staff +2: refused in silence; unready the staff first).
- *seen* (Player 316, 2026-12-18, Treasures' Triboar Waterbaron try 4, `player_lab/p316/wb/wb4_scr.log` 11:13:36): **a Magic Missile on an enemy caster who has begun casting makes it lose the spell** (drider J, 17 damage, 'LOST A SPELL'): keep one instant (MM, a wand) for the turn after an enemy caster's BEGINS CASTING; and Hold Monsters takes a spellcasting drider out where Hold Person can't.
- *seen* (Player 317, 2026-12-18, Treasures' Yartar Kraken base, `player_lab/p317/kb/kb3_scr.log`): **round 1 by instant items beats four bolt-casting sorceresses**: an Ice Storm wand on one knot killed two 20-HP sorceresses outright and a Necklace of Missiles on the other left them at 2 and 11 (Magic Missiles finished them in round 2); no bolt reached us, where two earlier tries opened with delayed casts and lost to bolts before them.
- *seen* (Player 317, the same fight): **in Treasures a member who moves keeps CAST on his menu** (ANNA moved off a corner and could still cast), and **a diagonal step costs 2 of the move points**: plan a soft member's escape in straight steps where it must go far.
- *seen* (Player 318, 2026-12-18, Treasures overland south of the Dessarin bridge, `player_lab/p318/wi/ogres2.log`): **in a wanderer fight with enemy clerics (ogre shamans, cleric 5) the fighters must not run ahead on MELEE before the casters fall**: a shaman held AMBER, then HAL, and one blow each took them from 61 and 96 HP to dying; Fireball/Ice Storm/Hold Monsters on the shamans first, fighters GUARD by the casters.
- *seen* (Treasures, the Way Inn's 13, Player 319): a wand used by hand (USE) goes off at once, before the foe casters' delayed spells: the Wand of Ice Storm did 20 to every figure of a tight knot and killed three 20-HP sorceresses in round 1. Against a knot of low-HP casters, open with the wand, not Fireball (they save for half).
- (Treasures) *seen* + *code* (Player 324, Orlumbor's Talos temple, 2026-12-18; ECL1 26 0xA3B2-0xA5B2): **in a crystal battle the colour is the faction of the first foe to fall**, and a colour already held gives none ('attack a different opponent first'). With a missing colour in the fight, damage nothing of the held colour until a foe of the missing one is down: hold the others (Hold Monsters, Hold Person), strike the missing faction's foe (`want=N`), then blast. Held foes 'smash a crystal'; only the first faller counts.
- (Treasures) *seen* (Player 324, the Talos temple's door, 2026-12-18): **MEMORIZE has no unmemorize**; a slot frees only when its spell is cast, and the rest re-learns what was cast. A doorstep swap (more Resist Fire) needs the rest after the cast, and a 90-minute buff (Resist Fire, cleric 9) can't outlast a 5-hour rest: plan the memorized list at the rest before.
- (Treasures) *seen* (Player 325, Orlumbor's tunnels, 2026-12-18): **a giant kampfult's grab ('IS CRUSHING <member>', fx 144) takes MOVE and CAST off the member's menu** (AIM USE GUARD QUICK only): plan the grabbed cleric's spells for after the kampfult dies; Fireball and Stinking Cloud from untouched magic-users cleared two kampfult rooms (one in round 1 with two Fireballs on a knot not yet in contact).
- (Treasures) *seen* (Player 325, Orlumbor's rubble room, 2026-12-18): **bulettes that 'push up from beneath' bite before the party's first turn**; heal fully before the door. Hold Monsters (up to 4) held 2 of 4 in one cast and a held bulette died to one blow; later casts found them UNAFFECTED, so pair it with an instant Stinking Cloud on the others.
- (Treasures) *seen* (Player 326, Farr Windward's secret office, 2026-12-18): **great margoyles shrug off Stinking Cloud** (only the city guards with them choked); **the Wand of Ice Storm is the answer**: instant by USE (can't be lost to a hit), one 3d10 roll on every square with dx²+dy² ≤ 5 of the aim, no save; four charges and some blows killed eight margoyles in 3 rounds with ours at d² 8 untouched. Ready the wand in camp first (an unreadied wand isn't on USE).
- (Treasures) *seen* (Player 326, the Port Llast tour's pirate boarding, 2026-12-18): **the Hosttower mages and sorceresses of the third wave stay idle behind walls while none of ours is in their sight**: hold the pocket's mouth against the pirates until they are dead, then shoot from squares no caster sees (map them from the field print) with Fireball from two mages; walking out of the pocket (try 1) drew Ice Storms and Lightning onto two fighters. When every foe is dead the game asks 'CONTINUE BATTLE?' each round: NO ends the battle as won.
- (Treasures) *seen* (Player 327, Port Llast's iron golems (19), 2026-12-18): **the second LG IRON GOLEM appears behind the party at the end of round 1** (from the SE door while the first goes round to the west gap): a choke at one side is no plan; only the +3/+4 swords hurt them (120 HP, AC 0, 2x 4d10), so keep the casters out of both golems' paths, and a dying member is **BANDAGEd** by any neighbour on its turn (the menu's BANDAGE).
- (Treasures) *seen* (Player 327, Port Llast's black-robed spy (21), 2026-12-18): **a single-target Hold Person (save -2) held the cleric-9 spy at once and SIR's next blow killed him**; a Fireball on the giant-zombie knot took 18 of 41 each: the Hold, not Magic Missiles, is the answer when a cleric with Slay Living starts in contact.
- (Treasures) *seen* (Player 331, Mirabar's spies, four people and boat men, 2026-12-19): **two Stinking Clouds on round 1 (instant, 2x2, within 3 squares of the caster) plus Hold Person on the rest won three caster-heavy fights with nobody hurt**; a cloud aimed 4 squares off is refused by the game.
- (Treasures) *seen* (Player 332, Mirabar's purple worms (13,0), 2026-12-19): **Stinking Cloud takes purple worms: two of three were helpless at once ('CHOKES AND GAGS') and died to one blow each**; their first strike (before any turn of ours) killed a cleric-9 at full HP on one load of two: a set fight with a first strike against worms is a reload-and-retry, not a plan fault.
- (Treasures) *seen* (Player 332, Mirabar's miners' battle (1,0), 2026-12-19): **two Ice Storm wand charges on one aim covering a knot of 8 ogre casters (MU5 ogre mages, cl5 shamans with Hold Person) took each from 41 to 4 HP and no enemy spell went off**; a Fireball finished them. Instant area damage on a casters' knot in round 1 beats Silence (card 5).
- (Treasures) *seen* (Player 333, the Firemines' X6 yeti chamber, 2026-12-19): **yeti packs frighten: fighters and magic-users 'FORCED TO FLEE' every round, the clerics held; no Remove Fear in Treasures' grimoire.** Plan for a scattered party: the first Fireballs from round 1 (delayed casts from members no foe reaches) decide it; four Fireballs killed 5 chiefs and most hounds, the scattered fighters came back to mop up.
- (Treasures) *seen* (Player 334, the Firemines' remorhaz and umber hulk lairs, 2026-12-19): **remorhaz shrug off spells (Stinking Cloud and Hold Monsters 'UNAFFECTED'; one Magic Missile went in) and umber hulks resist Hold Monsters; against 2x2 melee foes, two fighters on the gap's squares so no 2x2 fits beside the casters, and the rest hit the one in contact, won in 2 rounds, none down.**
- (Treasures) *seen* (Player 335, Fireshear's sea cave W15, 2026-12-19): **a frightened member can leave the battle for good ('GOT AWAY': SIR and MT, scattered before our first turn), and a frightened magic-user gets no CAST and no GUARD (MOVE AIM USE QUICK)**; ice hounds' cold hurts 3-7 even on a miss: keep magic-users out of their reach.
- *seen* (Player 336, Treasures W15): a beholder fires DISINTEGRATE (a 69-HP paladin to 0 in one ray) and Flesh to Stone and casts Sleep; it starts with its escort around a party it can reach: kill it in the first rounds with everyone fresh, never last.
- *seen* (Player 337, Treasures W15, 2026-12-19): **Ice Storm (and so Cone of Cold) does nothing to yetis and ice hounds** (cold creatures: no HP moved); a beholder at melee range fires a DEATH RAY and a DISINTEGRATE RAY each turn (two deaths in 3 rounds) and casts Slow on most of the party: a rush that arrives over two rounds loses; in Treasures a potion must be READIED before combat USE drinks it.
- *seen* (Player 338, Treasures W15): a protection cast in a two-stage fight's last rounds (Minor Globe) carries into the next stage: buff for stage B while stage A's mop-up runs.
- *seen* (Player 339, Treasures W15, 2026-12-19): **range is no shelter from a beholder**: at 3 and 5 squares it killed a fighter and turned a cleric to status 7 (stone) in one turn, and it re-casts Slow every round (a Dispel cleared it, re-slowed the same round); spells bounce off it (Magic Missile did nothing). Bows at range only feed it rounds: its fight wants its HP gone fast.
- *seen* (Player 341, Treasures, Bjorn's Hold door room): reinforcements that arrive in later rounds can enter **behind** the party (here through a gap in the wall at our back); a 'back to the wall' start needs a fighter on each gap, and a cleric with no spell left guards instead of walking to melee.
- (Silver Blades) *code* (Combat 180, Talonius' Silver Blades cbtacts.pas and combat.pas, read only; DOSBox save J): **a caster struck before its turn has no CAST that round** (any damage clears it; it comes back next round): in a melee, a caster's spell goes in before the foes close or from behind the line.
- *seen* (Player 342, Treasures, Bjorn's Hold door room): **a plug on a gap dies to save-or-die and Hold from casters behind it**: SIR and HAL held the 2-square gap against 4 masters, but the arriving spies' Slay Living (HAL) and Hold Person (SIR, then one blow) killed both; plugging a gap needs the casters beyond it stopped (Silence, Magic Missile) the round they arrive, not only the fighters.
- *seen* (Player 343, Treasures, Bjorn's Hold eerie flame): **foes that start interleaved with the party: put the fighters on the squares touching them by party order** (ENCAMP ALTER ORDER sets the start squares), the casters on the squares nothing touches; then area spells go to the far knot only. Won with none down where the same band beat a casters-in-front party twice.
- *code* (Player 346, Treasures, Freezefire's Lair ECL1 38's rest script 8059, read in DOSBox): **an area's rest script can make some squares wander every 5 minutes (99%) and others never**: read the "on rest" script's table before resting in a hostile area; the tunnel's end (7,8) there rested 12.5 h unbroken, the path squares broke every FIX.
- *seen* (Player 346, Treasures, yeti wanderers): **a yeti chief squeezes a grabbed member for ~15 a round** while the casters guard: kill the chief first (Hold Monsters, every fighter on it), cure the grabbed one at once.
- *seen* (Player 347, Treasures, Freezefire's finale): **a fight whose script runs the next fight with no camp ends with the last foe kept alive until the party is cured**: half 1 ended with 3 members unconscious at 0 (the dwarf allies killed the last master), and the next fight began with them still down. Hold the last foe (or GUARD every fighter) and cure first.
- *seen* (Player 347, Treasures, the finale's half 1): **Minor Globe does not stop a black-robed mage's Hold Monsters (5th level)**: round 1 a mage held HAL, GAUHOK and AMBER together and a spy slew GAUHOK; restart and hope for initiative, or Silence/hit that mage first.
- *seen* (Player 351, Champions, Throtl's gate A1): **aim a Sleep's 3x3 at the deadliest foe that fits it, by MANUAL** (here a 3rd-level warrior): one Sleep took 3 warriors and 5 hobgoblins at once, three Sleeps put all 15 to sleep before any blow landed; then one blow each, warriors first.
- *seen* (Player 352, Champions, Throtl A9 and a patrol): **kill sleepers at once, walking to them:** a Sleep lasts only a few rounds; two warriors and a baaz woke while members out of reach stood guard. Sleep on an enemy caster behind undead: the 3x3 only has to miss ours (the undead in it don't matter).
- Check a spell's aim list before CAST commits it: in Champions, ABORT SPELL at the aim loses the spell, and a foe behind a wall corner isn't in the list (move the caster first; a cast may follow a move). *seen*, Player 353, Throtl A23.
- *code* + *seen* (Combat Chat 182: Pool v1.3, Curse's and Silver's SpellPotionOfSpeed; DOSBox, Silver's save J): **a Potion of Speed cures Slow instead of hasting**: a slowed member drinks one to act normally again (no haste on top; a second potion hastes).
- *seen* Champions A5 (Player 356): a level-1 cleric's TURN routed 8 skeletons and 2 zombies at once (one cleric's TURN failed the same round); with only turned undead and a charmed foe left the game asks CONTINUE BATTLE, and NO ends the fight with the area's reward.
- *seen* Champions temple (Player 357): the key door (Throtl 7,6 E) lands on B11 at once and the cleric's surprise Hold Person took 3 of 6 before anyone acted; two level-2 TURNs routed skeletons, a zombie and the ghoul, one Sleep took the cleric: save before stepping through a door the Cluebook calls an ambush.
- A charmed member stays charmed after the charmer dies (Champions B5, PfE on her did not stop the black robe's Charm): plan to wall off or hold the charmed member, not only kill the charmer. *seen*, Player 358, Champions B5 try 2.
- *seen* Champions temple patrol at 10,2 (Player 359): 3 clerics in a row behind 4 warriors: a Sleep 3x3 centred on the clerics' middle square (the warriors' row inside, ours one row out) took 2 clerics + 1 warrior, Charm Person took the third cleric, and Silence on one cleric held only him: no Hold came. At B5 the same foes' Hold landed after one of our turns: put the first instant spell on the clerics, not the mages.
- Against several enemy clerics with Hold Person, aim the mages' instant Sleep at a square (even an empty floor gap) whose 3x3 holds the casters and none of the melee fodder, which would otherwise use up Sleep's count; PfE on all six for the save bonus (*seen*, Champions B5, Player 360).
- *seen* Champions catacombs C2 (Player 361): in an ambush started in contact, two instant Sleeps aimed at empty-edge squares (28,11, 29,14) whose 3x3s held both enemy mages and no member put 5 of 9 foes down before any foe spell; the clerics' Holds then took the awake warriors next to us. A Sleep box can take fewer than its occupants (2 of 5): plan the Holds for what the Sleeps miss.
- *code* + *seen* (Combat Chat 183: Curse's and Silver's SpellFireShield / EffZapAttacker; DOSBox, Silver's save J commander fight): **Fire Shield on a front-liner punishes melee**: every blow landed on the shielded figure from an adjacent square hits the attacker back for twice its damage, from magic (a trooper's 7 cost it 14); hot flames give +2 to saves against cold but double unsaved fire damage, cold flames the reverse: pick hot against cold casters, cold against fire. In Silver a computer's area spell is aimed with no check for its own side (a necromancer's Lightning Bolt took its own trooper).
- *seen* (Player 362, catacombs C4): a baaz killed in melee unreadies the killer's weapon ("LOSES HIS WEAPON"); after any baaz fight re-ready every fighter's weapon before the next fight. C3's undead all went to two cleric-3 TURNs: TURN before spells on skeletons/zombies.
- Krynn's combat menu has no DELAY: a fighter who'd wait for a Sleep can only GUARD or act; and an area aim chosen before a fighter moves can catch him (AXEL walked into a Sleep box and slept). *seen*, Player 363 (Champions, catacombs patrols).
- Patrols with 2-3 enemy clerics: a Magic Missile on a cleric before his turn costs him the cast; else one Hold Person can hold three members in round 1 (two went down). *seen*, Player 363.
- Krynn's DELAY is there, one level down: DONE → GUARD DELAY QUIT BANDAGE AUTO SPEED (*seen*, Player 360, temple B8: SIR and BAND delayed; the Rule Book p.9 lists it too); the line above ("no DELAY") means only the top menu. Strategist 5, 2026-12-20.
- Krynn: a dying bozak explodes (1-6 to every adjacent figure) and a twice-killed aurak becomes a lightning ball and then blasts its neighbours: kill both with spells or missiles, and step one empty square away from an aurak after its second death (*book*, Cluebook pp.54-55; Journal p.19). Strategist 5, 2026-12-20.
- Champions: an enemy black-robe mage's Charm Person takes a fighter who runs ahead alone; keep the line together and Sleep the mages from 8 squares; a cleric's Charm Person on the charmed member brings him back (*seen*, Player 364, C11).
- Champions: falling back out of a distant caster's sight drew the melee foes into our area spells while their mages stayed put (*seen*, Player 364, C11, a fresh planner's S8 plan).
- Champions: a fighter whose blow kills a baaz "LOSES HIS WEAPON" (stuck in the stone): fists (1d2) for the rest of that fight, and the sword is back in the pack UNREADIED after it; re-ready before the next fight, ready a spare sword mid-fight, or kill baaz with spells and missiles (*seen*, Player 365, a patrol and C13: both fighters' logs).
- Champions: Sleep takes few level-3 figures (one warrior of four in a 3x3) but reliably a lone level-3 caster and the level-1 hobgoblin leaders: aim each Sleep on a caster's square, one Sleep per enemy mage in round 1, including the far one (*seen*, Player 365, C13 and C19's retry).
- Champions: an unidentified wand reads plain "WAND" and USE doesn't list it until it is readied (a mage with a quarterstaff readied must unready it first; readying in combat cost no turn); ready it at camp before the fight it was kept for (*seen*, Player 366, C20).
- Champions: the Wand of Ice Storm's storm at a square beside the white dragons killed both (14 HP each on the record), both hobgoblin leaders and a hobgoblin in round 1, nobody of ours 3 squares off touched; Resist Cold and Bless at camp one step before (*seen*, Player 366, C20).
- Champions: the knight's tithe as a Crown knight took 12 of 111 steel, 1 of 3 gems and his one jewel; trade a knight's money off before the overland walk to an outpost (no VIEW on the overland map) (*seen*, Player 366).
- Champions: entering a town from the overland advances the clock 12 hours, so buffs cast at camp on the overland are gone at the gate (Bless and PfE lost at Gargath); spend nothing before an entry fight, rest instead, and buff in the fight (*seen*, Player 367, Gargath D1).
- Champions: at Gargath's gate a cloud on both elvish rogues from LUNA's first turn (she stepped 2 squares out of reach first) and two Holds on the evil fighters won the fight in two rounds; the danger left was two ogres on a mage at the corridor's west end: keep the mages out of the ogres' reach after the cloud (*seen*, Player 367, D1).
- Champions: after Gargath's gate fight the upper gate house drops rocks (each member 1d6, the downed too: a 0-HP mage went from unconscious to dying): cure a downed member before the fight ends or clear D16 (*seen* + *code* ECL2 48 8B55, Player 367).
- Silver Blades: a thief reads magic-user scrolls only from level 11 (a fighter / thief 10 sees an empty page: USE does nothing), and a fighter can't even ready one (WRONG CLASS); give scrolls to the magic-user or a cleric (cleric scrolls) and keep Read Magic for unread ones (*code* + *seen*, Combat Chat 184: Talonius' Silver Blades AddScrollSpells / ClassCanCastSpell, DOSBox save J: DURGIN and NESSA's read MAGE SCROLL 3 SPELLS).
- *seen* (Player 368, Champions, Gargath): a melee walk into a square under our own Stinking Cloud leaves the striker nauseated and helpless, and one blow kills him: while our cloud stands beside the line, fighters strike only what is next to them (fight.py `--hold all`).
- *seen* (Player 368, Champions, Gargath D9): a kapak's hit can paralyse (SIR, 8 damage, then PARALYZED) and the next kapak slays the paralysed member at once: kapaks first (Stinking Cloud on them, MM), never two kapaks beside one member.
- *seen* (Player 369, Champions, Gargath D11): an evil curate's Hold Person from 4 squares held two of ours in round 2 and he walked through our Stinking Cloud to slay the held fighter: in a fight with a curate, break or hold the curate in round 1 even when snakes or undead are the larger threat (card 5).
- *seen* (Player 369, Champions, Gargath): a baaz's "LOSES HIS WEAPON" only unreadies it; the weapon is back in the pack after the fight: READY it again before the next fight.
- *seen* (Player 370, Champions, Gargath D12): kapaks were UNAFFECTED by Sleep (x4), Hold Person (x2) and Stinking Cloud; kill them with damage (MM, blows, the Ice Storm wand: 23 cold killed two outright) before they paralyse anyone; save Sleep and clouds for the baaz.
- *seen* (Player 370, Champions, Gargath D11): a lone evil curate fell to one cleric's single-target Hold Person (save -2) in round 2, then died to one blow; Hold Person reached about 11 squares, the Ice Storm wand was refused at 9 (worked at 6).
- Champions: **Stinking Cloud's reach is 3 squares**: the aim at 4 (25,11 from 29,13) was refused; check every fallback aim's 2x2 (aim, right, below, below-right) against our squares before typing it (*seen*, Player 371, Gargath wanderers: a mistyped 26,12 put AXEL in our own cloud and nearly cost him).
- Champions: **Charm Person on evil fighters (F5) failed three times out of three** (UNAFFECTED / no change); a cloud on the one in our ring (2x2 squares clear of ours) made him helpless and one blow killed him (*seen*, Player 371, Gargath wanderers).
- Champions: **Turn undead clears a ghoul-zombie band** (BOO and BAND, cleric 4: ghouls turned, zombies destroyed); MM the elvish curate first (*seen*, Player 371, Gargath wanderers).
- Champions: **after REST, FIX x2 and a FIX broken by wanderers, the clerics had no Holds, PfE, Bless or cures left** (the mages kept theirs): check CAST's list after any FIX before a set fight; re-queue and REST (*seen*, Player 371, Gargath 5,0; cause unread).
- Champions: **hold the neck, don't advance:** at Gargath's gate (D15) the x=28 column is three squares tall; AXEL, SIR and BAND standing there with the mages behind won, where the front pair running 4 squares ahead lost (paralysis, then a helpless kill) (*seen*, Player 372, D15 tries 1-2).
- Champions: **Silence 15' on a foe moves with him:** a silenced elvish rogue walked into our line and silenced MOONSHINE and SIR; put it only on a caster who stays back (*seen*, Player 372, D15).
- Champions: **BANDAGE (the DONE menu) stops a dying member** (status 5 to 4), also by a member who moved beside him that turn; a member held or helpless in a foe's Stinking Cloud dies to one blow: get him out of reach or kill the foe beside him first (*seen*, Player 372, D15).
- Hold Person's spare picks: name each target by hand (a filler pick on a foe Hold can't take, a draconian, wastes the save bonus and, in the tool, the whole Hold); two killers named and EXIT beats three picks with one immune (*seen*, Player 373, Champions E1)
- Champions: **kapaks take no spell we have, Magic Missile included:** LUNA's MM at a kapak (8 HP) left it at 8 (an earlier run saw MM do nothing to a baaz); Sleep, Hold, cloud don't take them either: only blows. Their hit paralyses (as Hold) and the next kapak kills the helpless member: **a mage must never stand at an open end of the line kapaks can walk round** (*seen*, Player 374, Gargath Keep E14 try 1: MOONSHINE at the block's open east corner, slain in round 2).
- Champions: **a Sword knight's tithe is taken on entering any town or outpost** ("donates his money to the knighthood": 166 of 186 steel, a gem and a jewel; 20 kept); there is no VIEW on the overland, so hand his money over **before leaving the last town** (*seen*, Player 374).
- Champions: **a member who slays a baaz may lose his weapon in the statue, magic ones too** (AXEL's Long Sword +1 in E15 try 1; SIR's and BAND's swords/maces in E14; "LOSES HIS WEAPON"): kill baaz with Sleep then fists, Magic Missile, or arrows; keep the good weapon for kapaks and bigger foes. *seen*, Player 375, Gargath Keep E14-E15.
- Champions: **Sleep can take kapaks** (E15: two kapaks asleep from two Sleeps, though E14 showed "KAPAK IS UNAFFECTED": a save, not an immunity). *seen*, Player 375, Gargath Keep E15.
- Champions: **Stinking Cloud leaves a kapak that fails its save helpless** (one blow kills it; E16: one cloud, three kapaks dead in round 1; E14's lone cough was a save). *seen*, Player 376, Gargath Keep E16.
- Champions: **baaz without weapon loss: Sleep them, put weapons away in the fight (VIEW, ITEMS, READY: no turn used), fists on the sleepers**; plain swords that slew sleeping baaz were kept twice (the loss is a chance). *seen*, Player 376, E17 and a wanderer.
- Champions: **train as soon as the hall's next level is reached:** TRAIN gives one level and cuts the experience to one short of the level after next (a fighter at 9,000 trained to 3 kept 8,000; a good cleric at 8,000 to 2 kept 7,499), so experience past that is lost; training is free and the hit-point die is the class's (fighter and knight d10, cleric d8, mage d4) plus CON's bonus (*seen*, main 270, DOSBox at Throtl's hall).
- *seen* (Player 377, Champions, Gargath Keep E18, `player_lab/p377/e18/f1.log`): **young black dragons (24 HP, L8) fall to Stinking Cloud and blows**: one gagged helpless in the cloud and died to one blow; Magic Missiles and the front pair took the others in two rounds. When the dragons start against our front, no Ice Storm aim misses ours: keep the wand and cloud the back pair.
- Champions: **the tithe can be sidestepped on the overland:** one step outside a town, MOVE ENCAMP opens camp with VIEW, TRADE: hand the knight's steel and gems to another member before entering the outpost. *seen*, Player 378, overland 14,4.
- *seen* (Player 379, Champions, Jelek F7, `player_lab/p379/f7/f1.log`): **a member held by an enemy curate is freed by Dispel Magic aimed at him** (BAND's Dispel at BOO: the hold effect was gone from his record before the next turn); when foes start in contact, a Fireball's only safe aims are 2+ columns beyond our line's end (dx2+dy2 > 10 from every one of ours): F7's 31,14 still took 7 of 13.
- *seen* (Player 379, Champions, Jelek patrol 10,11, `player_lab/p379/w1/f1.log`): **the Wand of Ice Storm covers less than a Fireball:** aimed at 27,9 it hit only the two foes at dx2+dy2 4-5, not those at 8-10; plan it as radius 2.
- *seen* (Player 380, Champions, Jelek F13, `player_lab/p380/f13/f1.log`, `t2/f1.log`): **a black dragon's breath does a fixed 24 (12 on a save), whatever its HP left** (a dragon at 4 HP breathed 24), up to 3 members a breath: 25-HP mages die to two; put PfE on the mages (dragons are evil: +2 saves) and kill dragons before round 2.
- *seen* (Player 380, Champions, Jelek, `player_lab/p380/f14/f1.log`): **two C5 clerics' TURN in round 1 ended a 9-undead pack** (every zombie and a ghoul destroyed, ghasts and a ghoul turned): TURN before any spell on mixed zombies, ghouls, ghasts.
- *seen* (Player 381, Champions, Jelek graveyard 4,0 and 4,4, `player_lab/p381/g2/f1.log`, `g3/f1.log`): **ghasts cross the field in round 1 and paralyse the nearest member; a paralysed member dies to one blow** ("SLAYS HELPLESS ... WITH ONE CRUEL BLOW"): PfE on the front member before the fight, and the ghast beside a paralysed member is the first target of every blow and missile.
- *seen* (Player 382, Champions, overland 2,2, `player_lab/p382/w1/f1.log`): **the game's AUTO readies each member's missile weapon (bow, staff sling) and unreadies the shield**, and it stays so after the fight: re-ready swords, maces and shields in camp after any AUTO fight (a bow must be unreadied before the sword will ready).
- *seen* (Player 383, Champions, the Tomb's dragons 1,12, `player_lab/p383/plan_36.md`): **a pack of four large foes starting in contact still leaves Fireball aims two squares beyond them** (25,9 and 27,9 caught three each, no member within 3): two Fireballs, then missiles and maces on one foe at a time won with no damage taken.
- *seen* (Player 384, Champions, the Tomb's crypt door 12,15, `player_lab/p384/plan_f12.md`): **Hold Person held no draconian** (two casts, six picks on kapaks and bozaks: no held effect) and a Magic Missile left a bozak untouched, while **Stinking Cloud felled kapaks and bozaks alike** (helpless: one blow kills): against draconians open with clouds and Fireball, not Holds.
- *seen* (Player 385, Champions, the Ogre Base's assassins H15, `player_lab/p385/h15/try1.log`): **bozaks cast Stinking Cloud on us**: in round 1 it took two front members helpless and a sivak killed one with a blow; against bozaks start out of their reach or kill/silence them before their turn.
- *seen* (Player 386, Champions, H15 the assassins, `player_lab/p386/h15/try2.log`): **a melee hit on a draconian caster before his turn stops his spell** (AXEL on the bozak touching him: no cloud that round); **Fireball is the bozak killer** (20 each, saves or not; they explode on the knot); Stinking Cloud and Silence did nothing to bozaks, sivaks or the aurak (only a baaz choked).
- *seen* (Player 386, Champions, H15): **the aurak immolates** (2-4 to each adjacent member every round), Dispel Magic strips one of its effects, and **on its second death it explodes: 10 and a stun to each adjacent member**: finish it from range or with one hitter beside it.
- *seen* (Player 386, Champions, H15): **never step onto our own cloud's squares** (SIR walked onto 27,13 inside MOONSHINE's cloud: helpless, slain to dying); a dying member is saved by **BANDAGE** (DONE menu) from a member beside him.
- *seen* (main chat 273, Champions, the Tomb's skeletal dragons 1,12 on AUTO, DOSBox frames `lab data/c273/krynn/klab/tr273/auto36/a7-a58`): **a plain long sword and a staff hurt skeletal dragons in full** (SIR LOIN 7 and 8, BOO 6) **while darts and sling stones do 0-1** (MOONSHINE 1, LUNA 0 twice): against them, re-ready melee weapons after AUTO and don't spend the mages' turns on missiles.
- *seen* (Player 387, Champions, H3 the meeting, `player_lab/p387/h3`): **in a mixed fight, read each figure's side before round 1** (record byte +0x18A: 1 hostile, 0 ours; the field tool counts allies as foes, so its cloud and Fireball lists are wrong there); with 14 allied ogres, two clouds on the 4 foes touching us and blows on the helpless won without a hit taken.
- *seen* (Player 387, Champions, the second outpost): **camp TRADE of coins refuses silently when the receiver is too loaded** (LUNA, BAND, BOO took nothing; AXEL with the Girdle took 3,548 steel); check party.py after each trade.
- *seen* (Player 388, Champions, Neraka J12, `player_lab/p388/j12/try1.log`): **bozaks cast Lightning Bolt** (MU4 in the records; two bolts, one bouncing through five figures, took both mages from full to 3 and 5 HP before Luna's delayed Fireball went off; it was lost). Against 2+ bozaks open with what goes off at once (Magic Missile, Stinking Cloud) at them, or a Fireball from a mage they can't reach first; their death explosion hurts their neighbours (their own too).
- *seen* (Player 388, Champions, Neraka base): **FIX and REST inside the base are broken by patrols** ("GUARDS SPOT YOU AND ATTACK", ~2:45 in, 4 times in a row); a broken rest keeps only some of the queue: re-read the spell list and queue again before the next rest.
- Champions: **kapaks (draconians) shrug off Stinking Cloud** ("KAPAK IS UNAFFECTED" x2 in one cloud, the bozak in it coughed) and **their bite paralyses: a paralysed member dies to the next kapak's one blow**; against kapaks open with Fireball or Magic Missile and kill the ones touching a member first; Hold doesn't take draconians either (Player 373). *seen*, Player 389, Neraka Prison patrol 1 (`player_lab/p389/kpat1`).
- Champions: **J7's pursuers (4 baaz + 4 bozaks) only come when Maya isn't with the party**: with her, Sir Karl dies, she flies off and the event ends (ECL 64 at 8821, [4C8B]). Take Maya into Neraka's base. *code*, Player 389.
- Champions: **a knot of draconians on two rows facing ours: Fireball an empty square 3 rows behind them** (J9: 27,9 caught all five on rows 11-12, ours on rows 13-14 at dx²+dy² ≥ 16); bozaks killed by it explode among their own. *seen*, Player 389, J9 and the patrol after.
- Gold Box: **bozaks are casters: kill or interrupt them first** (a hit before their turn spoils the spell); **they explode on death (1-6 to every adjacent square)**: finish them from range, not with a member beside them; a bozak dying next to other wounded bozaks can chain-react: look for that when picking the first target or the Fireball square. (*Jeremy*, the Lead's note 2026-12-20 18:27)
- Champions: **4 bozaks packed together died to one Fireball** (K patrol at 10,10: 2 died of the fire, the explosions finished the rest); put the Fireball on the bozak knot first. (*seen*, Player 390, K)
- Gold Box: **evil curates cast Hold Person on our back line** (K patrol 14,6: BAND, BOO and LUNA held in one cast); kill or hold the curates in round 1, keep the held members out of every free foe's reach. (*seen*, Player 390, K)
- Champions: **a green dragon's poison breath reaches the whole party from the start (6 squares away) and does its full 36 even after the dragon is cut to 27**; two breaths in a round kill 59-HP clerics; don't take K's dragon lair at level 6 (*seen*, Player 391, K 3,14, p391/drag).
- Champions: **baaz that die turn to stone and unready the killer's weapon**: check every fighter's READY after a baaz fight (SIR and AXEL fought K's fights with fists) (*seen*, Player 391, K).
- *code* (Player 392, Champions, the second outpost's hall): **Champions' level tables are its own, steeper than Pool's** (START.EXE unpacked 0xF8CD): good cleric 7 at 90,000, White mage 7 at 100,000, Rose knight 6 at 125,000, fighter 7 at 70,001: check the table before promising a party "the XP for level N".
- *seen* (Player 392, Champions K 0,9): an exit on a square's on-move fires only on a **step attempt** (MOVE, then Up facing the way out), not on arriving facing it; when an exit text doesn't come, try stepping forward.
- *seen* (Player 393, Champions, the Southern Outpost): **the camp MEMORIZE queue is kept only after YES at "MEMORIZE THESE SPELLS?"**: a NO (or an Escape past it) drops the queue, and REST then has nothing to learn (MOONSHINE went into I11 with no Fireball). After queueing, read each caster's CAST list after the rest, before the door.
- *code* (Player 393, Champions, the Southern Outpost, ECL2 68): **the street checkpoints (events 3, 9, 16-19, 33-35) raise the alarm if attacked** (98B5: 9CC6 "ONE OF THEM SOUNDS AN ALARM", then `[4CA4]` bit 1); only I8 (36, 9,4) doesn't. The south half is reached without a checkpoint **through I8's square once it's won** (9,4 -> 9,5 -> south).
- *seen* (Player 394, Champions, the Southern Outpost): **EXIT from an open aim spends the spell** (two Stinking Clouds refused for range, then EXIT: gone); check the range with AIM's TARGET before choosing the spell, or pick another target.
- *code* (Player 394, Champions, the Southern Outpost, ECL2 68 0x81AE): with the alarm set, **rest only inside a building** (the square's info bit 0x80); outdoors REST breaks every 10 minutes and each break drops the MEMORIZE queue.
- *seen* (Player 395, Champions, the Southern Outpost, Jadefang; p395/jade.log 22:01:22, the HP drops in try 2): **a green dragon's breath hits every figure on the field, his own troops too** (36 = his max HP, 18 on a save; it killed 3 of his sivaks); spreading out doesn't help. Win by **Magic Missiles first** (instant, always hit) and keep every member at full HP at the door: one failed save leaves a full-HP mage dying, not dead; a second breath kills.
- *seen* (Player 396, Champions, Jadefang replays, 2026-12-20): **Krynn's BANDAGE sits on the DONE submenu** (GUARD DELAY QUIT BANDAGE); a cleric who DELAYs keeps his turn for it after a breath; a dying member left two rounds dies (LUNA, try 3).
- *seen* (Player 397, Champions, the second outpost's inn, 2026-12-20): **queue every caster's spells and REST without leaving camp**: MOONSHINE's queue (Stinking Cloud, Ice Storm) was gone after I left the inn's camp and came back; the three queued after re-entering kept theirs. And at training's SPELLS TO CHOOSE (every level's unknown spells on one page), move the light and read it back (Up, Down) before L.
- *code* (Player 397, Champions, Sanction, ECL3 block 80): **the dark elf (L14) before the woman**: every event of the woman's chain (the dragging, the screams, the warehouse, the cell) tests his fight's flag; walk them first and nothing happens.
- *seen* (Player 398, Champions, Sanction L14, 2026-12-20): **bashing a locked door costs 10 game minutes**: Prayer and Bless cast in camp before the bash had lapsed when the fight began; buff after the door, or in round 1.
- *seen* (Player 398, Champions, Sanction L14, p398/l14/fight1.log): **an enemy mage acts early; break him with Magic Missiles (instant) before clouds**: try 1 opened with clouds and his Lightning Bolt bounced down our diagonal (LUNA 26 HP); try 2, two MMs (11 + 16) on him in round 1, then held, won clean.
- *seen* (Player 399, Champions, Sanction L18, p399/guild/fight1.log): **a knot of fighters across the room is a Fireball's best case**: 5 evil champions (42 HP) in a 3x3, two Fireballs at the knot's centre killed all five in round 1 before any reached us; open with both mages' Fireballs when the foes start bunched and out of reach.
- *code* (Player 400, Champions, Huerzyd M9, ECL3 block 81 8941-8979): **a trap no one can remove can still pay: SPRING TRAP runs the same TREASURE as REMOVE TRAP** after a 2d8 gas hit on each member; check the ECL before leaving a trapped treasure, and spring it with every member over 16 HP.
- *seen* Champions (Player 401, Huerzyd 6,5): a kapak's bite paralyses and a sivak "slays helpless" the next turn: kill kapaks beside a fighter first, or keep a fighter beside anyone paralysed; Holds on six draconians all failed (save or resistance): don't build a draconian fight on Holds.
- *seen* Champions (Player 401): camp FIX heals the whole party (cures, rest, relearn) in one press; then queue the casters' spells and REST.
- *code* Champions (Player 401, ECL 80BA, Huerzyd): a dungeon's "safe rest" can be a few squares only (Huerzyd's caves: event 25 at 7-8,11-12; elsewhere y >= 10 interrupts 100%): read the area's on-rest handler before resting.
- *seen* (Player 402, Champions Duerghast O4): Bless and Prayer cast in camp on the square before a set fight's trigger (one step, one game minute) still stand when the fight opens; the start without them saw all 8 foes in two Stinking Clouds save, the start with them gagged 5.
- A dying member is cured by hand at once (the fight tool drops a cure aimed at the dying), and a cleric doesn't melee skeletal knights (2 blows of 13-14 felled BAND); in a corridor patrol, Fireball at the square 3 beyond our front so dx²+dy² > 10 for every member (*seen*, Player 403, Duerghast).
- *seen* (Player 405, Champions Duerghast O7): bozaks' death blast hits every neighbour, theirs as well as ours (3-6 each); kapaks dissolve into acid; in a corridor where the bozaks stand in front, two Stinking Clouds on the front pairs left them helpless and none of their spells landed.
- *seen* (Player 406, Champions Duerghast O13): Hold Person is "UNAFFECTED" on sivaks and bozaks every time: plan clouds, missiles and melee against draconians, never Holds; a bozak casts Lightning Bolt, Magic Missile and Stinking Cloud (O13: LUNA gagged by a bozak's cloud).
- *seen* (Player 406, Champions Duerghast O15): the Footman's Dragonlance is two-handed (unready sword and shield first) and hit an adult blue dragon for 88 = SIR's current HP, a 50-HP dragon dead in one blow: keep the lance-bearer at full HP and walk him next to a dragon in round 1.
- *seen* (Player 407, Champions Sanction): a shop's APPRAISE sells gems and jewellery one at a time (TAKE them onto one member first): 116 gems gave 13,405 steel and 34 jewellery 41,057, enough for a 14,000 Wand of Magic Missiles; sell the pile before deciding the party can't afford a wand.
- *code* (Player 407, Champions Duerghast, ECL 82): a buff for a fight behind a stair goes on before the stair: the walkway's fight (Sir Lebaum) starts the moment the stair lands the party, so the last camp is the square before it; and with no unmemorize, slots for a doorstep spell (Resist Fire) must be emptied by casting in earlier fights, then filled at the last rest.
- *seen* (Player 408, Champions Duerghast O17): a death knight's fear sends members fleeing (TERRIFIED, FORCED TO FLEE, then struck from behind) and his Fireball did 12 to Resist Fire members (25 to one): Resist Fire x6 plus four members on him at once killed him in two rounds (Protection from Evil 10' on BAND didn't stop the fear in AXEL and BOO beside her).
- *seen* (Player 409, Champions O18): a dying bozak's explosion hurts its own neighbours too (kill a helpless bozak standing among its friends; a baaz, a kapak and a sivak took 3-5), and the Footman's Dragonlance killed a lone blue dragon at once again (88): with the lance wielder beside a dragon on his turn, spend nothing else.
- Krynn: a weapon that sticks in a dying baaz comes back to the pack unreadied after the fight; check each fighter's THAC0 and damage after every baaz fight (*seen*, Champions, Player 410: SIR fought four fights with fists).
- Krynn: Sleep puts bozaks (4 HD) to sleep; two Sleeps beat a 4-bozak band without spending clouds (*seen*, Champions, Player 410, the Citadel stair).
- Krynn: a red dragon's breath does a fixed 33 (16 with Resist Fire or a save) along a line toward its target, and hit the mages (33 HP) and clerics each time; four Magic Missiles on one red (33 HP) kill it before it breathes, so the mages open with MM, not clouds (*seen*, Champions, Player 411, the Windcaptain's chamber, f_p20b*.log).
- Krynn: don't step a fighter into your own Stinking Cloud's squares: SIR coughed three turns there and lost every attack (*seen*, Champions, Player 411, P20b try 1).
- Krynn: right after the reds, the citadels crash: 3d6-ish to everyone at once (14 and 8 seen) with no turn to heal; anyone under 15 HP when the last foe dies (or at 0) dies; cure before the last foe falls (*seen*, Champions, Player 411; ECL 96 931A DAMAGE).
- Krynn: a potion (and a wand) does nothing until READIED: READY, then USE (camp or fight); a Potion of Healing healed 7-9 (*seen*, Champions, Player 412).
- Krynn: SIR's Footman's Dragonlance hit a red dragon for 62 in one blow (the lance's dragon damage): put SIR on the reds first (*seen*, Champions, Player 412, a patrol in the second Citadel).
- Krynn: an enemy enchanter (mu7) Lightning-Bolted a mage for 26 in round 1 after a 4-point MM wand zap failed to stop him: kill or cloud the enchanters with real damage first (*seen*, Champions, Player 412, Q9).
- Champions, Kernen (R): five weakenings bring the gate (R2) down to one wave (1 sivak, 1 red dragon, 2 bozaks), then "secured" and an ogre-guarded camp: R4 REVEAL with SIR (knight, CHA 18), both barracks TALK + YES (the fire), Gravnak (allied), the crown (14,7) taken and the old dragon (3,11) let take it (NO there = a fight with him) (*code* ECL3 block 97, *seen*, Player 413).
- Champions, Kernen: disguised, every patrol's menu (ogres, draconians, humans) is answered GREET (500 XP each) (*code* ECL 97, *seen*, Player 413).
- Champions, Kernen Base S1 (aurak + 4 sivaks, 5 ogre allies): **the aurak never showed in the mages' AIM list** (no MM line all fight, though adjacent fighters hit it): the lance and the sword killed it; its life: "GOES MAD" (back at 20 HP), "ARISES IN A NEW FORM" (20 HP: zaps a melee attacker for 7), then "AURAK EXPLODES!" by itself two rounds later: 5-10 and a stun to each adjacent figure (*seen*, Player 414, `player_lab/p414/f_s1.log`).
- Gold Box (Champions): **EXIT from an open spell AIM spends the spell** (MOONSHINE's MM and LUNA's Ice Storm lost, castat --exit): pick the target before CAST, or aim it at something (*seen*, Player 414).
- Champions, Kernen Base: **a patrol aurak (or S2's) with sivaks: Fireball the sivaks at an empty square beyond them (24,10 in the diagonal corridor), the fighters take the aurak; a cleric stepping away from the ball must not pass a live sivak** (3 back attacks took BAND 15 -> down) (*seen*, Player 415).
- Champions, Kernen Base S4: **with the foes in one knot touching our fighters, find one empty aim square 4+ from our nearest member that holds the aurak and 3 sivaks (31,13), and spend the Necklace of Missiles and the Wand of Fireballs on it round 1 (they go off at once): the aurak went mad and two sivaks died before their turns; then kill the sivaks before the aurak's last 1 HP** (*seen*, Player 416, f_s4.log)
- Champions, Kernen Base: **young red dragons take Fireball damage (half on a save: 9 against a baaz's 18) and one breath hits a wide cone (four members, 33 full / 16 saved)**: Resist Fire on the four non-fighters, then Fireball the knot from an empty square past it (S8: AT 28,16 caught the Master and five reds, ours 16+ away) (*seen*, Player 417, f_pat.log / f_s8.log).
- Champions, Kernen Base S7: **human guards met 7 squares off in one knot: two Fireballs at its middle (33,19) kill both 19-HP enchanters in round 1** before any spell of theirs, better than MMs one at a time (*seen*, Player 417, f_s7.log).
- Champions, Kernen Base S5 (Myrtani): **he is never offered as a spell target (MM, Dispel refused on his square); he casts Confusion (two clerics berserk) and his second death "ARISES IN A NEW FORM" jolts every member (11-18)**; open with a Fireball at an empty square past the knot (27,9 took 2 bozaks, a sivak, 3 baaz and 16 of his), the fighters do the rest (*seen*, Player 418, p418/f_s5.log).
- Champions, Kernen Base S6: **the roof has no square out of the three reds' sight; they start touching us at 77 HP: the Necklace, two Fireballs and the Wand of Fireballs at one empty square south of all three (27,16) killed two before their breath**; one breath took 38 from a Resist-Fire mage (down) and 19 from others; the breath scroll must be READIED before USE in a fight (*seen*, Player 418, p418/f_s6.log).
- Gold Box: **a caster hit before her turn has no CAST on her menu that round** (USE a wand instead) (*seen*, Player 418, MOONSHINE in S5).
- Pool (Champions not checked; fight.py assumes the same): **Stinking Cloud covers the 2x2 whose upper-left square is the aim square (the aim, east, south-east, south) and catches whoever stands there when it is laid and at every round's end:** pick the aim square so none of your fighters stands on it or on the squares just east, south-east or south of it (*code*, Talonius' Pool rebuild, cbtmap/magic notes on CloudCell and LayCloud; Coach 32, docs/efficiency.md 11).
- Game-run allies (the led Solamnic knights on QUICK) walk into our own Stinking Cloud and fall helpless to the foe beside it: cloud only where no ally can step in this round, or keep the allies on GUARD. *seen*, Player 421, DKK opening fight (a knight died at 24,13).
- DKK: Stinking Cloud's TARGET is offered only within about 2 squares of a magic-user at 27,14 (not at 3): check with MANUAL before moving on; EXIT after CAST asks ABORT SPELL. *seen*, Player 421.
- DKK Gargath Outpost: Sir Karl's grave (Cluebook B7, the alcove at 9,5) needs no fight: WAIT lets the Dread Wolf vanish, then the event's FIGHT / CAST offers CHARM SNAKES to the cleric with Snake Charm memorized (FIGHT costs bites; every member took 2-5 before the choice). *seen*, Player 422.
- *seen* A PATRIARCH among casters casts SLAY LIVING in round 1 (killed a 100-HP fighter outright): put every instant attack (MM, MM wand, a Fireball wand on the knot) on him first; Holds after (DKK Gargath patrol, Player 423).
- *seen* DKK overland: wights (6, with zombie mastodons) drain in melee even in a won fight (SIR LOIN 94 -> 86 max HP, Player 425 at 24,5); open with a Fireball (wand) aimed at a square inside their cluster (`@AT:x,y`, fight.py; `@GROUP` found no square once and wasted the charge) and TURN with both clerics, so fewer reach the fighters (Player 425, 25,2: no drain).
- *seen* DKK overland (Player 428, 24,2 and 20,3): 6 SKEL WARRIORs (MR 90, TURN no effect, one 1d12+3 blow each) out-hit a rested level-9 party in the open (AXEL down, a mage at 3 HP: reload); zombie mastodons and ghouls fall to two cleric-9 TURNs and two Fireballs in one round. Skeleton warriors: flee if FLEE takes, else a wall of fighters with the mages well behind; zombies/ghouls: TURN first.
- *seen* fight.py `SPELL@NAME` with the foe out of range exits the aim and the spell is spent (DKK, Player 429: two Ice Storms at HATORI 9+ squares off); open with a spell only on a foe in range, and keep mages off a large foe's back squares (a Hatori bit LUNA from behind, killed).
- Selling heavy spares in a shop can make a member heavier: the sale pays in coins and each coin weighs 1 (DKK: 2,000 steel offered for 450-weight plate mail); to lighten a slow member, drop or trade the spares, not sell them (*seen*, Player 430, Vingaard armorer, 2026-12-21).
- *seen* (DKK, Player 431, the dream battle `player_lab/p431/dream1/`): **a delayed area spell named at a foe (`FIREBALL@PATRIARCH`) keeps the name for its aim, and fight.py aims at the nearest one, even one beside our fighter**: edit `.fight_pending.json` to a safe `AT:x,y` before the aim opens, or name the square from the start.
- *seen* (DKK, Player 432, Vingaard's toll gang `player_lab/p432/g1`, `g2`): **street gangs with black mages cast HOLD MONSTERS in round 1 and their rogues then slay the held** ("SLAYS HELPLESS ... WITH ONE CRUEL BLOW"): lost when the first turns went to melee, won when both magic-users' Magic Missiles went at the mages first (card 5); a knot of gang foes 6-7 squares off takes one Fireball aimed at an empty square in its middle (all nine caught, Vingaard's bar).
- *code* (DKK, Player 433, ECL1 block 33 at 0x81E2-0x8360 and 0x9155, `player_lab/p433/ecl33.txt`): **Vingaard's red-door trail is a count, not a direction**: the voices' texts follow the number of red doors crossed (faint, louder, DEATH AHEAD, louder, STOP, louder, IN THE DOOR AT RIGHT, louder), not the door; crossing any other door (wall codes 4, 7, 9, b, d) says "WHISPERS FADE AWAY" and **drops the trail** (back to the candle shop's 4,9 to restart); Sebas appears on an event-35 square (12,11) only when exactly 9 red doors (codes 5, e) have been crossed since the candle shop: from 9,0 the 4th-9th are 8,1 S, 9,4 E, 11,6 W, 10,8 E, 12,7 S, 12,9 S, then step S twice. TALK, GOOD, YES (NO to "die to destroy him" skips the WHO question).
- *seen* (DKK, Player 434, the High Clerist's Tower crypts `player_lab/p434/t1/f.log`): **a level-9 cleric's TURN in round 1 turned all six WIGHTs at once (the skeleton warriors untouched): against drainers, TURN first, then Fireball the knot; the skeletons are steel's work.**
- *seen* (DKK, Player 435, the High Clerist's Tower crypts `player_lab/p435/t2/f.log`): **a member who walks out of contact takes every adjacent foe's free blow** (a mage at 48 HP stepped one square from two skeleton warriors: 42 HP lost; a cleric walking to cure him lost 45): with heavy hitters in contact, cure in place or GUARD; don't walk the weak out.
- *seen* (DKK, Player 436, the High Clerist's Tower crypts patrol `player_lab/p436/t5/f.log`): **skeleton warriors shrug off Fireball and Magic Missile (two Fireballs and six missiles: no damage); against a patrol of them without knights, spells are wasted turns: steel and cures only, and a line on HOLD lets them pile four on the flank member (a cleric 85 -> 6 in three rounds while the knight beside her was untouched): put fighters on the flanks and keep a cleric free to cure.**
- *seen* (DKK, Player 437, the crypts interrogation room `player_lab/p437/t1/f.log`, `t2/f.log`): **party order sets who starts where in a set fight: at 5,10 slot 6 starts on the exposed end in contact with two skeleton warriors (a 45-HP mage went 45 -> 0 in a round); put a fighter or the NPC knight in that slot, the mage last.**
- *seen* (DKK, Player 438, the High Clerist's Tower crypts 4,7 and 4,4 `player_lab/p438/t1-t3/f.log`): **against skeleton warriors with wights behind them, both clerics TURN in round 1 and everyone else holds**: all four wights turned three fights running (they stay at the far wall, the fight ends when the skels die); a Fireball named at a foe out of range is lost ("no target", EXIT spends it): aim by square; the end slot of the line takes the most blows, so put the toughest fighter there.
- *seen* (DKK, Player 439, the tunnels under the High Clerist's Tower `player_lab/p439/k3`, `k8`: f1.log): **a knot of foes that starts 12-17 squares off can be Fireballed by square at once:** both mages' round-1 Fireballs `@AT:x,y` on the unmoved knot (aims stay on the square) killed 4 of 5 zombie giants and 7 of 9 wights before any reached us; the fighters then just hold the line.
- *seen* (DKK, Player 440, K's tunnels `player_lab/p440/k14/f1.log`, `pat1`, `k19`): **a level 9 cleric's TURN destroys wights outright** (6 of 7 at 12,11 in round 1): with two such clerics, TURN first and keep the Fireballs for what's left; **skeleton warriors (magic resistant) pile on whoever walks out of the line:** MELEE walked AXEL or DURFEY to the front alone, 80-90 HP gone in two rounds; hold a line against a wall with the clerics in it, and cure by name.
- *seen* (DKK, Player 443, the Dragon Pit 8,5 and 3,10 `player_lab/p443/d8`, `wolf`: f.log): **skeleton warriors (60 HP, AC 2) came through Fireballs at full HP** (magic resistance): don't spend balls on them; Magic Missiles and steel. Before a set fight, order the party so the fighters fill the start's front row (in a corridor start, slots 1-4 face the foes); a front of clerics and a mage left AXEL and DURFEY unable to reach the Dread Wolf.
- *seen* (DKK, Player 444, the Dragon Pit 3,10 `player_lab/p444/wolf2/f.log`): **monsters walk straight at the party and slide along a wall in the way: a foe behind a wall may never come** (the Dread Wolf spent ~15 rounds behind one); hold the choke until the rest are dead, then advance **all together**, never one fighter at a time (a lone walker met the wolf and a wight: a death and a drain).
- *code* (Champions): the Southern Outpost's very large draconian force (14,7 / 14,8) comes only once the alarm is up ([4CA4] bit 0, set by I7 and by a few other events); before it the squares say THE GUARDS WATCH YOU AS YOU PASS. With it, RUN AWAY always works: YOU LOSE THEM IN AN ALLEY, at 10,15 W, no fight (ECL2.68 85D6-86D5; seen in DOSBox, main chat 276).
- *seen* (DKK, Player 446, the Dragon Pit courtyard `player_lab/p446/dd/f.log` 22:01-22:02): **a lone big foe that starts 8 squares off is on our line before the delayed Fireballs open** (the death dragon, 2x2, moved 34,13 -> 29,12 in round 1; both Fireballs found no aim clear of ours and were lost): against one fast foe open with Magic Missiles (instant, 18-24 each on it) and steel; it hit two members for 60 each in one turn, then died in round 3 to 4 Missiles and the line.
- **A Ring of Protection adds nothing over magic armour** (DKK: BOO plate +1 + ring +3 read AC -5 before and after; on LUNA with bracers it gave -2): give rings to the robed or the plain-armoured. *seen*, Player 448, Vingaard.
- A red dragon's breath (DKK, Ariela, 70 HP) reached 6 squares into a back pocket (25,12 -> 31,16) and killed a 53-HP mage outright (70, no save); our own Cone of Cold took the fighter standing in front of the dragon (36): before casting a cone, check no ally is between caster and target; keep mages more than 6 squares off a dragon or out of its line (*seen*, Player 449, p449/ar2/f.log).
- Red dragon (DKK Ariela, 70 HP): open with Magic Missiles (they go off at once; 3 MMs did 48) and blows, not Cones from a line of ours; her one breath after 31 damage did 35 to each of two members (70 to a failed save in try 1); Resist Fire from a cleric's spare slots on the mages at the door (*seen*, Player 450, p450/ar/f2.log).
- **Champions' turning: a cleric of Majere turns as 2 levels higher, and TURN takes the strongest undead in sight first, a failed roll moving on to weaker kinds** (BOO BEGONE, cleric 5, turned a GHAST and destroyed a GHOUL and a ZOMBIE at Jelek F14 on AUTO): send the Majere cleric's TURN first. A ghast's stench ("IS AFFECTED") costs the member nothing (the original marks the ghast itself); kapaks', ghasts' and ghouls' hits paralyse 100 rounds (elves are safe from ghouls only). *code* + *seen*, Combat 190, GAME.OVR 0x16021, 0x13747.
- *seen* (DKK, Player 452, Kalaman store 6,6): **worn "plain" armour can be unidentified magic** (AXEL's "PLATE MAIL" was +3, his SHIELD +2): ID before selling anything (the shop paid 3,950 for it and the sale was final: reload); the sheet's AC tells (bare AC 2, -7 in it).
- *seen* (DKK, Player 457, Cerberus' armory spoils): **a Ring of Protection adds nothing over magic armour** (BAND in PLATE MAIL +1 with the RING OF PROT +2 readied: AC stayed -4); give protection rings to robed casters, and only the best one counts.
- *code* (Champions, GAME.OVR 0x10DF0, Combat 192): **a kender's hoopak sets its own damage: 1d6+2+Strength beside the target, 1d4+1 further** (+ the hoopak's plus): it's a melee weapon first; shoot from range only when closing is costly.
- *seen* (DKK, Player 460, overland 23,2, `player_lab/p460/ov1/f.log`): **skeleton warriors shrug off Fireball** (two Fireballs: one hurt 20, the rest untouched: magic resistance): don't spend area spells on them; hold the line, cure the member they pile on, melee (THAC0 3-10 fighters beat AC 2).
- *seen* (DKK, Player 460, a shop's SELL): **the sale offer shows what's magic before any sale**: SELL, read the price, answer NO (a plain short bow 5, the +3 one 2,900; 4 plain darts 0, Darts +3 2,000); ID only what the price marks.
- *seen* (DKK, Player 460, Dargaard Keep floor 1): **two level-11 clerics' TURN in round 1 ended whole fights against wraiths, vampires and spectres** despite the Cluebook's "turning diminished"; when it misses, MMs and melee on the drainers first (a wraith patrol mixed into our ranks drained two members: reloaded).
- *code* (Champions, GAME.OVR 0x13312 and 0x12F8C, Combat 193): **SIR LEBAUM below half his HP gates in his GHAST round the party's first figures, and reflects one-figure spells 1 time in 10 (Silence always) onto the caster**: kill him from full in one round (area spells and blows, which he never reflects), not by single-target spells.
- *code* (Champions, GAME.OVR 0x33FCE, Combat 193): **a kender's YELL (once a fight) makes every foe that fails a save vs spells go for the kender first**: yell with a well-armoured kender in a doorway, not one in the open.
- *seen* (DKK, Player 461, Dargaard Keep floor 2): **TURN failed twice against 4 spectres + a vampire mage at the second floor's arrival** (BOO and BAND, level 11), where it ended floor 1's fights: there, kill the vampire mage first with Magic Missiles (it charms a fighter) and keep Dispel Magic for the charm; the death knight at 5,5 Fireballs into our front (SIR 53).
- *seen* (DKK, Player 462, Dargaard Keep floor 2, `player_lab/p462/dk2/g59/f.log` 05:58:38 and `gol/f.log`): **FLESH GOLEMs take nothing from Fireball** (a Fireball's text names the vampire mage and spectre beside one, not the golem; two Fireballs at 8 golems left all at 40/40): melee them, spend the fire on what stands with them. **A DEATH KNIGHT reflects spells** (Silence: "DEATH KNIGHT REFLECTS THE SPELL", `dk2/g55/f2.log` 05:43:07): no spells at him; melee killed him (50 HP) in a round.
- *seen* (Player 463, DKK Sturm's altar, p463/dk2/sturm/f.log): against several enemy clerics with save-or-die spells (SLAY LIVING) in contact at the start, open with what goes off at once (a Necklace of Missiles' fireball) plus Fireballs on empty squares: two tries of delayed casts lost a member each; the necklace try killed all 6 priests in round 1.
- *seen* (DKK, Player 464, Dargaard Keep floor 2's ambush, `player_lab/p464/dk2/vamp/f.log`, `f2.log`): **a VAMPIRE CLERIC (55 HP) dies in round 1 to two Magic Missiles + a Flame Strike**; but a fighter in contact with three vampires at the start was drained both tries (L9 -> 7): against vampires, the drain decides, not the caster; TURN (level 11 clerics) again did nothing.
- Champions, SIR LEBAUM: don't aim Silence 15' Radius at him (it always comes back on the caster, unless his own save holds) and expect a one-target spell back 1 in 10; once below half his HP he gates in four GHASTs on his turn, so take him from above half in one round or keep a TURN ready (turned ghasts leave the count); 1 in 20 a turn he dispels the effects on whoever your last spell aimed at, so buff before, not during (*code* + *seen*, Combat Chat 194, DOSBox with the Player's p408 save).
- *seen* (DKK, Player 466, Dargaard Keep top floor, `player_lab/p466/dk3/durfey/f.log`, `f2.log`, `soth/f.log`): spectres in contact at a fight's start drain in round 1 whatever the plan (TURN by two L11 clerics showed no text and turned nothing, as at the vampires): such a fight is a card-17 skip after two drains; **Lord Soth's DEATH KNIGHTs throw FIREBALLs in round 1 at a bunched party** (two blasts: 25 and 30 to each of the back row, both magic-users down): before Soth, check the Minor Globe is in the record (the camp cast may not take) and plan to spread or Silence the knot.
- *seen* (DKK, Player 467, Dargaard Keep top floor, the step into Lord Soth 12,6, `player_lab/p467/fx.py`): **SEARCH on makes each step cost 10 minutes**: camp buffs (Minor Globe 10 min, Bless 6) cast one step before a set fight run out at the trigger; turn SEARCH off before the doorstep buffs and check them in the effects after the step.
- *seen* (DQK, Player 469, Caergoth's dragons, `player_lab/p469/defeat_caergoth.md`): **a Dragonlance does the wielder's CURRENT HP to a dragon** (AXEL at 121 slew a held blue in one blow; at 85 he hit for 85), so keep the lancer out of every breath; **dragon breath here did its full damage (72, 36 on a save) though the green was down to 33 HP**: cutting a dragon's HP doesn't cut its breath; Hold Monsters failed on 4 of 5 dragons.
- *seen* (DQK, Player 470, Caergoth's dragons won on try 3, `player_lab/p470/t5.png`, `a2.png`, `a3.png`): **the square you step in from sets a set fight's start**: Caergoth's dragons from the N (11,8 -> 11,9) touched our whole front; from the E (12,9 -> 11,9, the omen at 12,9) only one blue touched AXEL and the green and the other blue stood 5-7 squares off. Then **Hold Monsters with ONE target** held the green (after 4 of 5 dragon saves made against multi-target Holds) and LUNA's two-target Hold took the far blue: held dragons die to one blow each; won in 2 rounds, no damage. Before a fight that went badly, try the other approach squares.
- *code* (Combat Chat 195, P237; Pool GAME.OVR 0xA4ED-0xA50F, START.EXE 0xBA:0xB73; Talonius' Pool v1.3, Curse, Silver combat.pas): **a member who walks into a Stinking Cloud and fails the save loses the rest of his turn** (no blow after the step) and stays helpless d4+1 rounds: walk round the party's own cloud, or step in only as the turn's last act.
- *seen* (DQK, Player 471, Draconian Caves loc 8 won twice, `player_lab/p471/saves/dq_F_loc8_door471` vs `dq_G_loc8_won471`): **a win's XP is shared only by the members standing at the end**: all 7 standing got 8,201 each, with SIR, AXEL and BOO unconscious the other 4 got 14,352 each (4 x 14,352 = 7 x 8,201 + 1) and the unconscious none: keep the low-XP members up when it matters, and don't count a win with members down as a loss of XP for the party.
- *seen* (DQK, Player 471, Draconian Caves locs 4 and 8, `player_lab/p471/defeat_crysia.md`): **auraks are UNAFFECTED by Hold Person; at 0 HP one GOES MAD, RISES IN A NEW FORM (HP back up), IMMOLATES (fire on its neighbours) and EXPLODES**: count two kills per aurak, and fight them with damage (Magic Missile, Flame Strike, blades), not Holds; members next to one when it dies take its fire.
- *seen* (DQK, Player 471, `player_lab/p471`): **check a save landed** (the file's time and checksum, and the camp screen before the keys): keys sent while the walking screen was still up saved nothing, and a won fight was lost to the reload.
- *seen* (DQK, Player 472, Draconian Caves loc 24, `player_lab/p472`): **a touch cure in combat: move the cleric beside the member first, then CAST; the aim's NEXT lists foes only and MANUAL starts at the last NEXT foe, not the caster** (aim by hand from there); and the party ORDER doesn't fix which corner the magic-users start in: read the first look's squares, not the order.
- *seen* (Combat Chat 205, DOSBox, main's sg042 4:2 ghouls, lab combat205 g3, h1-h3, p1, q03-q05): **a member who makes a Stinking Cloud's save on his step starts to cough: he may walk out and back in with no new save** (no dice drawn), **but loses CAST (the menu drops it; the code bars his items too, USE stays on the menu) and his AC goes to his rear AC, 2 worse** (LIRA AC -2 to 6): step a fighter through a cloud only when he needs no spell and isn't standing beside a foe.
- *seen* (DQK, Player 473, Draconian Caves loc 24, `player_lab/p473`): **a dragon breathes its full HP whatever its wounds** (a blue at 20 HP breathed 80 on SIR, 105 -> 25): against dragons, damage that doesn't kill buys nothing; kill or Hold, and spread the Fireball so each blast reaches 2-3 dragons 2 squares apart (both blasts did).
- *seen* (DQK, Player 474, Draconian Caves 23,7, `player_lab/p474`): **camp FIX raises a member at 0 HP (unconscious, not dead) to full** with the rest (DAENOR 0 -> 139, about 6 game hours): after a won fight, FIX before any walking; no cure spell needed for the unconscious.
- *seen* (DQK, Player 475, the shipwreck into Naulidis, `player_lab/p475`): **the wreck costs every member 10 HP before Naulidis starts**, and Lyzian gives one ring of free action (more come from the safe halls): give it to the front fighter at once and READY it (a second ring slot holds it beside a Ring of Protection).
- *seen* (DQK, Player 476, Naulidis 8,15, `player_lab/p476`): **memorize a Neutralize Poison before walking Naulidis**: the wounded palace guards' TRY TO HEAL needs the spell already in memory (none: "the spell is not ready", the guards and the staff/scimitar reward lost); and a barred safe-hall door that SHOUT and POUND don't open lets you in after LEAVE.
- *seen* (DQK, Player 477, Naulidis safe hall, `player_lab/p477`): **a cleric can swap a spell in camp without resting first**: CAST the unwanted one (camp-useless spells cast with no question), then MEMORIZE, EXIT the old list to the grimoire, pick the new one, KEEP, REST.
- *code*/*seen* (DQK, Player 478, Naulidis, ECL.GLB block 7 at 96C0-98BB, `player_lab/p478`): **Lyzian's Daenor mission comes only after 5 city missions have been drawn** (on steps, after the "dragon cruising nearby" text, one at a time); resting in a safe hall draws none: walk the city and finish each mission (escort to any safe hall) to bring the next.
- *seen*/*code* (DQK, Player 479, Naulidis 5,5 and 5,9, `player_lab/p479`): **a scripted find in a room may need LOOK** (Daenor at 5,5 starts only on LOOK/search; walking in prints the room name); and a lone monster that leaves the map ends the fight on NO to CONTINUE BATTLE? as a win (Marauder of the Deep, full XP).
- *seen* (Player 480, DQK Naulidis' tunnel 19,28, 2026-12-22): **the tunnel's set ambush (sea snakes, a giant squid, an eye of the deep) wipes a level-12/13 party on QUICK**: plan it (the eye first), don't QUICK it.
- DQK's Naulidis tunnel (rows 13-27, x 18-19) draws random fights often, also during a camp rest or FIX: QUICK wins them but can leave several members at 0; heal and save at once, and walk to a set fight's doorstep before the long rest when you can (*seen*, Player 481, 19,13-18,20).
- *book* (DQK Cluebook "Underwater Combat" and "Sea Snake"; Strategist 7, 2026-12-22): **underwater, fire spells fail, missiles don't work and slashing/blunt blows do little: unmemorize Fireball (a QUICK caster may waste turns on it), use Cone of Cold, Hold Monsters and thrusting weapons; Snake Charm (cleric 2) paralyses the cleric's HP worth of sea snakes**; swap it for Resist Fire on land.
- *book* (DQK Cluebook "Tips for Winning Battles" and "Dealing with Monsters"; Strategist 8, 2026-12-22): **a magic-resistance bar is set by the caster's level** (enchanted baaz/traag/kapak: under 20th; enchanted auraks, skeleton warriors: under 30th; the five-headed dragon: under ~25th): below the bar, spend spells on buffs and the plain foes and fight the resistant ones with Prayer + Bless and melee (the chromatic dragon: a hasted lancer, the book's own answer); **Dispel Evil** is the cleric's answer to creatures summoned from other planes.
- *code*+*seen* (Player 482, DQK ECL block 7 A746): a set ambush can be keyed to a second visit (first step on the row sets a bit, the next fires it); a fight that "didn't happen" may just be armed: read the handler before calling it skipped.
- *seen* (Player 482, DQK 19,28): a delayed multi-target spell's aim (Hold Monsters) opens on our own party: step NEXT until a foe's name shows before each TARGET; out-of-range foes are listed but TARGET takes nothing.
- *seen* (Player 483, DQK 19,28 ambush): the eye of the deep fell in round 1 to two fighters' blows (attack by moving into it: DKK's weapon AIM has no TARGET); Hold Monsters on squids and sea snakes came back UNAFFECTED; QUICK fighters among sea snakes lost AXEL (dead): keep the fighters off QUICK there and Neutralize Poison ready.
- *seen* (Player 484, DQK 19,28): in Dark Queen, Neutralize Poison is camp only and does not raise a member killed by poison; Snake Charm leaves the snake helpless (one blow kills it) and reaches about 12 squares: against sea snakes, charm them and keep the mages behind the fighters.
- Fire elementals in DQK's Celanost air pocket hang back at range 2-5 while the mages' MMs (17-24 a cast) chip them; fighters on GUARD waste the fight: walk the fighters in (*seen*, Player 485, Celanost 14,36).
- *seen* (Player 486, DQK Celanost random fire fight): Cone of Cold hits members in its path (LUNA's cone aimed W through AXEL: 48 to him); aim it only with no member between caster and aim. Ice Storm caught all 5 elementals in a wide knot (13 each): the opener against a fire knot.
- *seen* + *code* (Combat 208, DKK Sir Durfey's fight in DOSBox; Pools' rebuild): Death Knights' combat menu shows BANDAGE (row 24, after DELAY) only while a party member is dying; B on any member's turn bandages the first dying member (no adjacency in Pools' rule), leaves them unconscious, and ends that turn: use it before the dying count runs out.
- *seen* (Player 487, DQK Celanost F3 at 5,37): Magic Missile does nothing to fireshadows (twice, Players 486-487; Ice Storm 20-25 and magic blows do); a member hit by them turns to green fire after the fight (HP falling): cure him to full in camp at once (Cure Critical + Cure Serious x2 took AXEL 97 -> 124, STATUS OKAY)
- *seen* (Combat 209, DKK Nightmares fight in DOSBox, slot J): Death Knights' QUICK hands the member to the computer for the rest of the fight at once (no menu for him in later rounds), so press it only on a member you won't need to steer; SPEED 9 slows the messages enough to read a bandage or a miss.
- A spell-immune caster with mirror images (DQK's dark wizard, Celanost 0,37): only melee hurts him; a hit before his turn stops the spell he began before the fight; every caster hit by his area spell loses CAST that round, so spread out before the door and put the fighters on him first (*seen*, Player 488, DQK).
- *seen* (Player 489, DQK Celanost 0,37): to pass a fight by edit, set the bit the event tests before its fight (the trigger), not only the one it sets after the win; DQK's monster XP is in MONCHA.GLB (`tools/original_player/dqk/mon.py`)
- *seen* (Player 490, DQK Celanost F4): green fire burns 1-4 HP a round **during** the fight, on top of the fireshadows' immolations; it killed AXEL (dying -> dead within a round): once a member has green fire, read his HP every round and cure him in the fight (a cleric beside him from the next round), not only after. Fireshadows: Hold Monsters UNAFFECTED; Ice Storm often misses one in its area (magic resistance, likely).
- *seen* (Player 491, DQK Celanost F4): against fireshadows, aim each Ice Storm by MANUAL at the empty square between two of them, at least 4 columns from our nearest fighter; they keep range 2 and immolate, so the fighters must step in to finish them.
- **Ice Storm underwater does next to nothing** (1 HP to each of five sahuagin; DQK, Celanost's water side): use Magic Missile and blows there (*seen*, Player 492, the sled's escort at 14,30).
- *seen* (Player 493, DQK tunnel random fight): **Snake Charm takes no aim** (cast it; the aim list never offers the snake) and leaves the sea snake HELPLESS; Death Spell aimed at a sea snake did nothing visible (once).
- *seen* (Player 493, DQK Naulidis after the eggs): rests in the NW safe hall are broken every 4h10 by flavour scenes (one gives presents: cloak, trident, elfin chain); spells still memorize across the broken rests: rest again until the queues are empty.
- *seen* (Player 494, DQK F7 Talhook): **sahuagin priestesses open with Silence 15' on the back row** (all four of our casters silenced by round 3; one save in five): kill or silence them before they cast (instant MMs from both mages in round 1); Hold Monsters did nothing to sahuagin, Hold Person nothing to a priestess.
- *seen* (Player 495, DQK F7 Talhook): **our Silence 15' cast on an enemy priestess goes where she goes**: she walked into our ranks and silenced BAND with it; silence a caster who stays away, otherwise kill her (MMs: 23 a cast took one priestess 32 -> 9 in round 1).
- *code* (Combat 211, DKK GAME.OVR 0x237DE; *seen* in the opening fight): **a knight leads friendly computer-run knights into the party's hands** at a fight's start: each party knight (status OKAY) tries each friendly NPC figure on QUICK with INT over 3; the chance by the knighthood byte (1, 2, 3: 20, 40, 80) + 5 per CHA over 13 against 1d100: SIR LOIN (3, CHA 18) always leads, so the knights fight as the player wants.
- *code* (Player 497, DQK Hizden ECL b10 83A3/96A6): **a town door event can need a facing**: ECL var [0011] is the party's facing (0 N, 1 E, 2 S, 3 W); Ezra's door fires only stepping east into it. Nothing on the square: turn to the wall with the door code and step into it.
- *seen* (Player 500, DQK Luminari L6): **Hold Monsters takes four picks before it goes off** (t on a picked or HELPLESS foe does nothing; the aim stays open until four are chosen); with every foe held, **CONTINUE BATTLE? NO ends the fight as a win with the full XP** (5,257 each). Two mages' two Holds each held 5 ettins and 4 two-headed trolls in two rounds.
- *seen* (Player 500, DQK Luminari L2): **camp FIX away from Luminari's safe square (1,15) draws a wandering fight** (enormous spiders and huge bats at 8,16: two dead on QUICK); heal at 1,15 or by spells on the walk, and save right after a set fight.
- *code* (Player 501, DQK Luminari ECL b11 8195-8255): **Luminari's camp hordes are counted**: each won spider/bat fight adds 1 to [0137] (save byte 310); its low two bits pick the next horde and the camp's interrupt chance (30%, 50% for the third horde, then 0): win three and rest freely below the vortex; heal in camp before the third, which is the biggest.
- *seen* (Player 501, DQK Luminari L6): **Hold Monsters is a delayed cast**: its aim opens on a later turn, not on CAST; a tool looping on menus must stop on the open aim. With fewer than four free foes in range, Escape closes the aim and the picks made still take.
- *seen* (Player 502, DQK Luminari L5-L6): a target on a stairs square makes a re-routing walker ping-pong between levels (the arrival is beside the down stairs) and in the vortex every step costs HP: walk one route to the stairs and stop.
- *seen* (Player 503, DQK Luminari L7 beholder war 22,3): **Death Spell killed none of 4 umber hulks and 4 gorgons** (all at full HP after it) and Hold Monsters took no beholder: spend the 6th-level slot elsewhere there; Delayed Blast Fireball on the hulks' knot took them 47 -> 8.
- *seen* (Player 503, DQK Luminari L7 19,6): **the steel-jaw trap is harmless**: with no thief, ADVANCE passes ("the steel jaws quiver ... nothing happens"); NOTHING only pushes you back.
- *seen* (Player 504, DQK Luminari L7 beholder war 22,3): **beholders petrify in round 1 and shrug off fire**: they start touching the front, fire FLESH TO STONE, DEATH and DISINTEGRATE rays from their first turn (SIR stone in round 1), and a DBF and a Fireball covering their squares left two at full HP; plan beholders as save-or-die melee targets, not blast targets.
- *code* (Player 505, DQK Luminari L8 21,14; ECL 12 A328): **the fire elementals' chest is 15 elementals (72 HP, 3d8) and is on L8's only route to L9**; they start far (range 8): Ice Storm did 14-29 to one; plain maces do 0; QUICK mages and clerics lost it: hold or kill them at range before contact.
- *seen* (Combat 212, Death Knights ECL1.36, DOSBox): **the keep's healing after the opening fight spends a memorized cure** (YES at WILL ... CAST CURE LIGHT WOUNDS?) and the commander's gift (a +1 item, 400 XP shared) follows; **in DKK a cast spell stays pending and the next rest relearns it** (REST TIME 4:15 for one level-1 cure), so rest at the keep before the commander's chamber, as he asks.
- *seen* (Player 506, DQK Luminari L8 21,14, fire elementals): **against a big knot of high-save monsters, Magic Missile beats the area spells**: MM did 20-37 a cast at range, Hold Monsters (a delayed cast in DQK, 4 picks) held 4 of ~16, Ice Storm and Cone hit one or two packed on our front row; memorize MM in every slot before such a fight.
- *seen* (Player 507, DQK Luminari L8 21,14, camp): **a spell can be emptied from a slot in camp to make room for a better one**: CAST it where it can't be cast, "LOSE IT? YES" (the game queues it back: EXIT discards that queue), MEMORIZE the replacement, REST: 5 Sleep/Charm slots became 5 Magic Missiles before a fight that needed damage. A Spiritual Hammer did 0 to fire elementals, like a plain mace.
- *seen* (Player 508, DQK Luminari L9 2,25, gorgons + a beholder): **when only an unreachable save-or-die foe is left, "CONTINUE BATTLE? NO" ends the fight as won** (full XP, done flag set): answer NO the moment the rest are dead instead of trading rays with it; MMs did nothing to the beholder, 23-34 to each gorgon.
- *code* + *seen* (Player 509, DQK Luminari L9 2,25; the Pools rebuild combat.pas EndOfRound / charhlp.pas CountTeams): **CONTINUE BATTLE? is asked only when no foe is left in play**, so a fight can't be ended early by NO while a beholder lives (corrects Player 508's line above: that beholder must have left play); kill it by weapons or don't start the fight.
- *seen* (DQK L7 beholder war, Rematch 2, 2026-12-23): a beholder's rays and Cause Serious reach the back of a corridor party; a member out of the line behind a wall took no ray and no SLOW: put the members who can't hurt it out of its sight, not just further back.
- *seen* (DQK L7 beholder war, Rematch 3, 2026-12-23, `rm1/try2_rm3/rm_a.png`): **to strike a 2x2 monster, AIM MANUAL onto the square it covers next to you** (RANGE 1, TARGET); AIM NEXT measures to its anchor square (RANGE 2) and offers no TARGET though it touches you.
- *seen* (DQK L7 beholder war, Rematch 3): members out of every beholder's line take nothing, and **beholders, hulks and gorgons all GUARD while no member is in sight** (2 rounds watched); hiding saves the weak, but FEAR (two casts in round 1) took both fighters, so nobody was left to hurt the beholders.
- *book* (DQK Journal, "Running Away"): a member may flee the battlefield if he moves faster than all enemies, not if slower than any (likely where a FEARed AXEL went at L7: unconfirmed).
- DQK: a readied bow gets no TARGET while a foe is adjacent, and GUARD isn't offered with a bow: keep the melee weapon ready beside foes and swap to the bow (VIEW, ITEMS, no turn spent) only with nobody adjacent. *seen* (DQK L9 2,25, Player 510).
- DQK *seen* (Rematch 4, L9 patrol, 2026-12-23): **a beholder doesn't hold back**: from out of sight at the start it was at range 9 in round 2 and in melee by round 5, casting FEAR every round (fighters flee one by one), SLOW through a Minor Globe; hiding works only where it won't follow. DQK's cleric list has **no Remove Fear**: Dispel Magic is the cure for a fleeing fighter.
- Retreating from touching foes costs a free blow for every step taken next to them (DQK, iron golems: a cleric 84 -> 8 in three steps); fall back before contact or not at all, casters first, then the front line (*seen*, Player 512, DQK L10 10,23).
- DQK *code* (Player 513, ECL 12 AEBA and 97AE, seen in DOSBox): **the false door is a key, not a dead end**: FORCE on Luminari L11's false door (the iron golems' prize) sets the flag that brings out the dying elf woman at L10 9,25 (the clue and the gear); a false door that ends a level is worth trying once before backtracking.
- DQK *seen* (Rematch 5, L9 patrol, DOSBox): **a missile weapon can't fire while a foe touches the shooter** (staff sling: no TARGET at any range), and **a missile on a HELPLESS foe slays it** (BOO's sling, range 4); a beholder's FEAR and CAUSE SERIOUS reach ~9-10, as far as a short bow (9): stepping back doesn't escape it, only being out of its sight does.
- DQK *seen* (Coach 35, coach3 c35, L42's horde in DOSBox): **a found magic weapon's bonus counts before it is identified**: BOO's Staff Sling +3 showed as STAFF SLING, yet THAC0 10 -> 6 and damage 2D4+3 once readied, and it hit a purple worm for 9; ready found weapons at once, don't wait for identify.
- In DQK a delayed spell (Hold Monsters, cleric spells) aims when it goes off, not when cast begins; a spell's aim list can open on the caster or an ally as a TARGET: read the name before TARGET (an MM killed its own caster). *seen* (DQK L42, Rematch 6)
- DQK *seen* (Coach 36, coach3 c36, L42 in DOSBox): **a hit on a caster whose delayed spell is pending loses it** ('GREATER OTYUGH ATTACKS BAND AIDA LOST A SPELL': her CURE SERIOUS WOUNDS); FIREBALL and CURE LIGHT / SERIOUS WOUNDS are delayed too: start them from a member no foe can reach this round
- DQK controls: at a turn's menu the keypad keys MOVE the member (MOVE LEFT shown); inside AIM they move the aim cursor; a cure's aim list holds only foes: MANUAL + keypad onto the ally, read the name before TARGET. A staff sling gets no TARGET while a large foe's figure touches the shooter (an otyugh at RANGE 2). *seen*, Rematch 7, DQK L42 try 2.
- *seen* (DQK L42, Rematch 8): a multi-target Hold's HELD/UNAFFECTED lines come in the foes' id order, not the pick order: read them against the ids to know which foe to kill with one blow.
- *seen* (DQK L42, Rematch 8): a member DYING beside foes is killed by the next blow (BAND, before any of ours had a turn): bandage at once, or kill or hold what touches the dying one.
- Silver Blades *code* (Combat 214, P242: Talonius' Silver Blades cbtacts.pas SweepAttack and its MON1CHA records): **no one sweeps in Silver Blades**: the sweep takes only level-0 foes and none of its 70 monsters is level 0 (the weakest, the LIZARD MAN, is 2; a CENTIPEDE 3), so plan on one blow a target there; the sweep's level is the best of fighter, paladin and ranger.
- DQK *seen* (Coach 37, coach3 c37, L42, members set DYING in lab RAM; Pools of Darkness's reconstruction does the same, *code*): **BANDAGE shows on every member's bar while any member is DYING, at any distance, and bandages only the first DYING member in party order** (not the nearest); it ends the turn. With two dying, the one later in the party order needs a second BANDAGE: cure or bandage by order, and guard the later one.
- DQK *seen* (Coach 37, coach3 c37, L42): **CURE LIGHT WOUNDS reaches only an adjacent ally** (MOONSHINE 2 away: no TARGET; SIR beside BAND: healed 10): a delayed cure's target must still be adjacent when the spell comes.
- DQK *seen* (Rematch 9, L42, two Hold Monsters casts; corrects Rematch 8's "id order" line): **a multi-target Hold's HELD/UNAFFECTED lines come in reverse pick order** (picks #18 #10 #9 #19 -> worm UNAFFECTED, HELD = #9; picks #21 #13 #9 #14 -> HELD = #14, slain helpless later; checked by which foes took no more turns). Rematch 8's picks went in descending ids, which reads as id order.
- DQK *seen* (Rematch 9, L42): **stepping away from adjacent foes costs one free blow from each** (one attack, not the full routine: MOONSHINE left 2 otyughs, took 14 and a miss), and a held foe gives none. Cure the mage first, DELAY her until it lands, then step her out to a square no foe touches.
- DQK *seen* (Rematch 9, L42): **White Robes can't read a red mage scroll**: SCRIBE lists only the white scroll's spells, and USE on the red one does nothing on the walking screen or in camp. Mass Invisibility from scroll 252 is closed to MOONSHINE and LUNA.
- DQK *seen* (Rematch 9, L42): **a member can step and then CAST in the same turn** (BAND stepped beside AXEL, then Cure Serious on him); Fireball aim panels go blank by sight (walls), on empty and foe squares alike: probe each candidate with `aim X,Y --dry`.
- Open a fight against a far knot with every Fireball before it breaks up: DQK L47's seven hydras at range 7-12, two Fireballs in round 1 downed four; a turn later the rest were behind a diagonal wall, out of sight (*seen*, Player 517, Luminari's 1st Deep 5,4).
- *code* (Rematch 10, Gateway HELP BIRD, MON6CHA/MON6SPC 40 and 55 read by Curse's effect numbering; not yet seen in Gateway): **a shambling mound halves weapon damage (81) besides AC -4 on the panel**, swallows on two arm hits (57), is immune to fire (112) and healed by lightning (84): only Magic Missile and helpless kills hurt it; plan the mounds' HP against the MMs, never against the fighters.
- *code* (Rematch 10, Curse's rules, Gateway's giant snake 67): **a paralyzing bite plus one more blow kills** (a helpless member is slain with one blow): kill or charm snakes at range; Snake Charm (cleric 2nd) takes snakes whose HP fit in the caster's, with no save.
- *seen* (Rematch 10, Gateway door save `gw265_star`): **QUICK is saved with a character**: Sir and Hal walked two rounds with no menu; Space during the game's turn gives the menu back. Check every member gets a menu in round 1.
- DQK *seen* (Player 518, L47 hydras): **in DQK combat a diagonal step costs 2 of MOVE LEFT** (AXEL "CAN'T GO THERE" on a diagonal with 1 left); foes in a walled pocket can sit on GUARD all fight: find the pocket's gap from the field picture and send the fighters in through it (one at a time meets only the foes beside the gap), not spells (no sight past the wall).
- DQK *seen* (Coach 38, coach3 c38 Luminari): **camp FIX casts the clerics' cures and rests to relearn them in one press** (SIR 20/123, AXEL 30/127, LUNA 10/57: all full, 5 game hours); **a spell cast in camp is queued to be learnt again** (MEMORIZE shows it starred; EXIT on SPELLS OK? drops it to choose another): REST after casting relearns the same spells.
- *seen* (Gateway HELP BIRD, Rematch 11, the fight's records in memory): a shambling mound fights at AC -4 from the front and AC 0 from behind, and a sword blow on it is halved (two blows of 5 from fighters doing 9-16 and 7-14): shoot it, flank it, never stand alone in its arms.
- *seen* (Coach 39, DQK, coach3 :94, VIEW AC): **magic body armour voids a Ring of Protection** (SIR LOIN -5 in Solamnic Plate + Ring +1 and -5 in Plate Mail +4 with the same ring), and **two protection rings don't add up** (LUNA TICK -3 with Rings +3 and +1 as with +3 alone): a "+4 armour" or a second ring may gain nothing; rank by the AC VIEW shows after READY (`dqsheet.py`).
- DQK *seen* (Coach 39, coach3 :94): **SCRIBE lists only the mage's own scrolls, and only those of the mage's robe** (MOONSHINE, white: his white scrolls' spells, not his red ones); hand each scroll to the mage of its robe before camping (`dqsheet.py fix`); the Gauntlets of Ogre Power are WRONG CLASS for a cleric.
- *seen* (DQK, Player 523, Kristophan 2026-12-23): a Ring of Protection adds no AC over magic armour (BOO, Plate Mail +1: VIEW -5 with and without), and two rings don't add (LUNA); coins weigh 1 encumbrance each (850 steel moved a cleric from move 3 to 9): carry coins on the 18(00) fighters.
- DQK *code* (Rematch 12, `dqmon.py`, the MONCHA records): **read the manual's immune column before planning melee**: iron golems take only +3 weapons, fire elementals only +2 (a Spiritual Hammer did 0 to them in L8), undead and the salamander need a plus; the whisper spider's bite is save at -2 or die (the L3 web's surprise-round death).
- *code* + *book* (DQK, Strategist 9, the gear audit 2026-12-23): **named treasure hides behind optional steps**: the Caves' Flail +4 needs the otyughs at loc 11 beaten and then SEARCH on; Naulidis' Staff of Striking and Scimitar +3 are the rewards for healing two dying elves; a beaten leader's own items (Talhook's Shield +2) should drop to the treasure screen (the Gold Box rule, not seen in DQK) and weren't taken. Before leaving any area, tick the Cluebook's "Treasure:" lines against the packs (darkqueen-baseline.md section 2).
- *seen* (DQK, the tombs' T2, Player 525): **QUICK swaps weapons on its own**: it readied the Footman's Dragonlances (shields off, AC 4 worse); after a fight finished by QUICK, READY sword and shield again. A start where every foe touches a member leaves Fireball no safe aim: abort it and open with Magic Missiles.
- *seen* (DQK, the tombs at 24,25, Player 526): **an ENORMOUS SPIDER's bite can kill outright** (BOO dead from 49 HP, poison, in a wandering fight that broke a rest): Fireball the spiders first and keep the clerics out of their reach; resting there drew a wandering fight both tries.
- *seen* (DQK, the tombs, Player 526): **Hold Monsters did nothing on purple worms** (three targets, each "IS UNAFFECTED"); two Fireballs on a pair of worms clear of ours, then melee, won with nobody swallowed.
- Against foes that win by blows, the shield's AC beats a two-hander's extra damage: DQK's iron golems, fire elementals and web spiders go from should lose to should win in the race when SIR and AXEL trade the Dragonlances (+5) for Long Sword and Shield (AC -5/-4 to -9/-7); against rays (beholders) it changes nothing; and keep a weapon that can hurt the foe (golems: +3 or better). *code* (dqrace.py v2 on the six fixed door saves, Rematch 13, docs/strategy/rematch/damage-race-bar.md)
- *code* (DQK, ECL.GLB blocks 26-27, Rematch 14): **the Tombs' set fights are bigger than the Cluebook suggests**: the circus's undead are five death dragons, three wraiths and two spectres; the vampire room is 21 undead (4 mages, 6 clerics, 6 vampires, 5 spectres); the web room 15 spiders; at a Kristophan party's level they rate 0.4-1.1: arrive levelled and buffed (`docs/strategy/darkqueen-pr.md`, "The ECL's counts").
- *seen* (DQK, the tombs at 19,25, Player 527): **shambling mounds take no harm from Fireball** (8 mounds in the blast, no damage line; the otyughs beside them took 20-52); Magic Missile (22-35 a cast) and swords kill them. **A mound that holds a member drains him fast** (SELIAS 89 -> 7 in about two rounds): pull the weak away first, and kill the mound on him before anything else. A foe walled into a pocket of the field (a diagonal wall) never comes out: walk two fighters round to it.
- *code* (Strategist 10, `docs/strategy/power-ratings.md`): **the battlefield can outweigh the levels**: Pool's Sokal army rates 0.2-0.9 in the open (lost at levels 2-3) and 9.5+ from a line of four against a wall, where about six foes can reach the party (won at level 3); and against drainers the ratio isn't the test: one hit is a reload, so ask whether they die before they land one.
- *seen* (Player 528, DQK, the Tombs' camp at 17,26, 2026-12-23): **Death Spell does nothing to spectres** (undead immune) but kills spiders and disir; **save after every won wandering fight** where camps draw them (a drain in the next one cost a won fight).
- DQK: a lair of 2x2 foes (worms, hydras) that starts 5+ squares off: round 1 Prayer, then Delayed Blast / Fireball / Ice Storm aimed at the far knot (one DBF hit 7 foes); they close slowly, so the mages get two rounds of area spells before contact (*seen*, Player 529, the Tombs 16,20).
- *code* (Rematch 15, DQK.EXE's turning table at 0x6948A and the PoD reconstruction's routine; `docs/strategy/darkqueen-pr.md`, TURN UNDEAD): **in DQK a cleric of 14+ turns wraiths, spectres, ghasts and mummies on any roll and vampires on 4+** (liches and the vampire casters on 10+, one d20 for the whole try, the highest undead first); **skeleton warriors and death dragons can't be turned** (undead level 0); each cleric gets one try per undead kind in the fight: TURN before blasting an undead room.
- *seen* (Player 530, DQK Tombs lair 16,20: 7 purple worms + 3 hydras): two Delayed Blast Fireballs on the two knots as the first two casts (they go off at once in DQK) killed 3 and halved 5; Fireball and MMs finished it in 2 rounds with nobody down. Open with both DBFs before anyone moves; fighters GUARD, NPC hangs back and shoots.
- DKK *seen* (Combat 216, the original in Kalaman): **in a town, camp only on a safe square**: Kalaman's rest script sets no interruption on its event-32 squares (6,11, the inns), so FIX there ran 615 minutes and healed; at 2,3 a FIX was cut short at 25 minutes ('GO TO AN INN!') and healed no one. FIX heals in party order with one pool: a cleric low on HP at the list's end heals last.
- *seen* (Player 531, DQK Tombs ECL 43 spiders, 23,7): **Neutralize Poison raises a member killed by poison** (BAND DEAD by a whisper spider's bite; BOO's Neutralize Poison in camp: 1 HP, OKAY, the ability scores unchanged): no Raise Dead, no CON lost; keep one in memory for every poison fight.
- *seen* (Player 531, DQK Tombs 24,1, T42): **the Footman's Dragonlance counts against death dragons** (SIR 123, AXEL 130 and 77 = their current HP, each one blow, three dragons killed); **a death dragon's breath does 60 to every member in its line from ~10 squares** (BAND 33 -> dying, SELIAS 29 -> dead): heal everyone over 60 before the far dragons come in, and keep low-HP members out of a line through the party.
- *seen* (Player 532, DQK Tombs 27,1, event 79): **TURN wrecks a mixed undead knot at high level**: BOO's TURN destroyed 5 ghasts and a zombie, BAND's then turned (ran off the field) the LICH and 3 VAMPIRE MAGEs and destroyed 5 zombies: the fight over in round 1. Against vampires and a lich in contact, TURN first.
- *seen* (Player 532, DQK Tombs, T42 try 2): death dragons close to melee within two rounds if the far knot is blasted (Delayed Blast 36,15, then 32,13) and they then claw instead of breathing (no breath seen); a fighter who moves out of a dragon's contact takes its free attacks and **loses CAST for the turn** (BOO); a cleric who moved without being hit kept CAST (BAND, Heal after two steps). **A vampire mage "ZAPS" whoever hits it** (SIR 24): Dispel Magic first, or spells.
- *code* (Player 533, DQK Tombs, ECL 42 930E / 80C6): **a square's rest safety can be a script flag**: the Tombs' rest handler reads [00AF] (0 = a 1 chance, interval 255; 1 = 50 per 24); the circlet ghost's pocket below 8,13 and the squares past the secret doors set it to 0: safe rests there as in the main hall.
- *seen* (Rematch 16, DQK rm1 lab, the L10 iron golems): **camp ALTER LEVEL scales every foe's HP by (level + 1) / 4** (save byte 0x26; golems 80 HP read 40 at Novice, 80 at Veteran, 120 at Champion on AIM): the level is a real lever on a fight's length; every Player and Jeremy save so far is Veteran (x1).
- *seen* (Player 534, DQK Tombs, T49 the coffin): **one TURN from a high cleric cleared most of a drainer knot** (BOO: 5 spectres, 3 wraiths, a vampire thief turned off the field in round 1; BAND's TURN the same round: nothing; skeleton warriors untouched): TURN first against a big undead knot, then blast and MM what stays.
- *seen* (Player 535, DQK Tombs, T49 the coffin, try 2): **a Delayed Blast on the drainer knot's centre in round 1 beats TURN** (LUNA's DBF at 24,10, an occupied square with no member within r² 12: 73 a foe, 36 on a save: all 5 spectres, all 6 wraiths and 2 of 3 vampire thieves down at once; the last thief fell to two MMs and a blow); **camp casts before a scripted fight carry into it** (Prayer, Bless, PfE cast in camp at the coffin, still on in round 1: VIEW showed id 49 dur 15, Bless dur 6, PfE dur 45). **An aborted spell is lost** (MOONSHINE's MM with no TARGET in sight: ABORT SPELL YES cost the MM and the turn).
- *seen* (Player 536, DQK fight 53): vampire mages take nothing from Delayed Blast and vampire clerics a quarter; plain vampires and spectres die to it on a failed save: fire spells thin the melee drainers, not the casters.
- *seen* (Coach 41, DQK coach3 lab, Tombs wanderers at 17,26): **DQK's QUICK leaves the casters idle**: three purple worms fell to the fighters alone in about 0.5 min (twice), but against spiders + disir the mages' and clerics' QUICK turns did nothing (no spell, no cure) and BAND went DYING at 79 s; SPACE gives control back at the next member's turn. `dqf auto` won that fight in 2.2 min with nobody hurt (card 19).
- *seen* (Coach 41, DQK coach3): **a delayed FIREBALL asks its target turns later, after the foes have closed in, and EXIT doesn't cancel the aim** (it comes straight back): aimed at the nearest foe then it burned five and then seven of ours. Cast it only on a knot well clear of every member (about 6 squares), and aim it on a foe's square (an empty one gives no TARGET: Player 526).
- *seen* (Coach 41, DQK coach3): **a held member dies in the next foe turn**: a mummy "SLAYS HELPLESS SIR LOIN WITH ONE CRUEL BLOW" (123 HP to 0) with no hold text logged before; watch for a new effect on a member, not only HP.
- *seen* (Combat 217, DKK Kalaman, ECL1.32): **in Kalaman's bazaar rest only on a lane square (the map's value 32) or at the inn**: inside, 'GO TO AN INN!' cut every rest short (eight in a row, 25-75 minutes each); after the note (MEET THE KIDNAPPERS IN THE BAZAAR TONIGHT) the bazaar centre (6,6) asks WAIT HERE? only from 14:00, the gate is locked then while the alarm is on, and a stall cut by day brings the VANDALS! THIEVES! cry; at the centre LISTEN then giving the sleepstone skips the three dragons' fight (the EVIL ATTACKS. fight follows).
- *code* (Player 537, DQK Tombs ECL 43): a square's event script, not the cluebook, decides where a camp is safe: one that writes the area's rest-danger variable to 0 (DQK's [00AF]; 16,7 in the Tombs' centre) rests with no wanderers; read the rest handler and the square's handler before camping.
- *code* / *seen* (Rematch 17, DQK T49, Player 535 t49.log 22:39 and the PoD rebuild's turn routine): **a cleric can TURN again in the same fight**: one try for each undead group the fight loads; "NOTHING HAPPENS" is a failed roll, not a used-up TURN, so try again while TURN is still on the menu.
- *seen* + *code* (Player 538, DQK Tombs 27,27, ECL 43 828E): **an exit square's prompt comes on the step that tries to leave**: the move handler runs when the party tries to step off the map's edge (facing S at 27,27: "DO YOU WANT TO LEAVE THE TOMB?"); stepping onto the square shows nothing. Try each blocked side of an exit square.
- *code* / *seen* (Rematch 18, DQK L9 and L7 films: p509/rnd_log509.txt, p504/war2_log.txt; the PoD rebuild's eye-ray routine): **a beholder's rays go by range**: disintegrate at 2 squares or less, flesh to stone at 3, death ray at 4, cause serious wounds at 5, then Fear, Slow and Sleep at any range; in reach it took out about one member a turn in three films: kill it first, and shoot it from range (bows): at 5 squares it has only the wounds ray, past 5 only its spells (DQK's own routine not read).
- DQK, Kristophan: a free safe rest in the Golden Stables' supply closets (17,2 then E E E N to 20,1: 'a safe place to rest', no steel asked); an inn is not needed (*seen*, Player 539).
- *seen* (Rematch 20, DQK films: player_538 worms.log, player_539 w3.log against player_537 t53.log): **a cleric's combat menu offers TURN only when undead are in the fight**; against purple worms or umber hulks it's gone, so there's no turn to waste and nothing to plan on it.
- *code* (Rematch 21, DQK MONCHA record 41 via `dqmon.py id 41`; `darkqueen-pr.md`, the next three areas): **DQK's Thenol wizard is a 22nd-level mage** (two Meteor Swarms, two Delayed Blast Fireballs; 40 HP, AC 10): in any New Aurim or palace fight it is the whole threat (0.2-0.9 with it, 4.3-13.1 without), so the round-1 Fireball goes on the wizards' squares, not on the warriors; the gate guards fight only on ATTACK.
- DQK Hulderfolk Wood: resting before hunger strikes teaches nothing; Elea's lessons come only on rests after "HUNGER WEAKENS YOU!" (walk until it, then rest; each lesson ends with full HP); in the Queen's ritual answer each question by the word's meaning (*code*, ECL 26 rest handler 81DA and ECL 27; *seen*, Player 540).
- DQK Hulderfolk Wood, the leaf riddle: count once (YES; any number), report it, let the Queen object, then at the tree answer NO to counting: Tass proposes pulling the leaves off, YES leaves one: tell the King 1; never CUT or BURN (*code*, ECL 28 903F-95A6, 835F-8929; *seen*, Player 541).
- DQK overland: a minotaur (League) patrol met without Thenol uniforms is passed by TALK (they ignore you) or FLEE; never ATTACK. *code* (overland ECL 9841) + *seen*, Player 542.
- DQK New Aurim prison: the cell doors open only to PICK (a thief) or CAST Knock memorized; BASH never does (any strength). Keep a mage with Knock (a white mage picks it at training) before the hostages. *code* (ECL file block 17, A915-AAE1) + *seen* (25 bashes), Player 544.
- DQK: SEARCH on matters in towns: offices' letters, papers, strongboxes and a Clay Pass show only while searching ([0019]). *code* (ECL blocks 16-17), Player 544.
- DQK: in a fight, USE needs the item readied first (the item list: `r` on the row, then `u`; `u` on a NO row does nothing): ready a healing potion before a fight. *seen* (Player 545, hydras on the overland)
- *seen* (Combat 218, DKK, lab combat218 f/q1, f/s1): **Death Knights' Kalaman bazaar fight (EVIL ATTACKS, after LISTEN and the sleepstone) wipes a party left on all-QUICK**: the four evil warriors close in at once and a BLACK MAGE's HOLD MONSTERS holds the rest (THE MONSTERS REJOICE in seconds, twice); fight it by hand, the two black mages first.
- DQK: in New Aurim, the optional fights you can talk past are the deadliest: the gate guards' and table guards' ATTACK, the temple of Hith's SPECIAL BLESS (it leads to the ancient human's 4 Thenol wizards) and the guard room's ATTACK all carry 22nd-level Thenol wizards (PR 0.2-0.5): take them only with the round-1 opening on the wizards. *code* (ECL 16:8D2C, 16:8F57, 17:8CB3-9134, 17:98A0), Rematch 22.
- DQK *book* + *code* (Player 546, the Journal's spell list, ECL 31 A915): **Knock is Red Robe only in DQK**; an all-White party with no thief can't open locked cells (PICK needs a thief's skill, CAST needs Knock memorized): bring a thief or a Red Robe, or plan to skip lock-only quests (New Aurim's hostages).
- DQK *seen* (Player 546, Kristophan's Peoples' Temple): **the temple's scroll stock is rolled on each visit** (red, white, cleric scrolls, 3,000 each, spells unseen until bought): a wanted spell may need several visits; check the robe before buying.
- DQK *code* (Player 547, ECL 34 823C): **the palace's draconian guard posts let a party through on SHOW SOMETHING? YES, CLAY TABLET** (the item appears only with the Clay Pass); MONEY, WEAPON and (without a flag) UNIFORM make them laugh.
- DQK *seen* (Player 547, the palace's 'Vhlarr magnar!' at 2,5, PR 1.1): **`dqf auto` loses a set fight with a dark wizard and auraks** (3 dead in 3.3 min; mages on Magic Missile): a set fight under 4 is fought by hand from a door save, the dark wizard and auraks blasted in round 1.
- DQK *seen* (Player 548, the palace's 'Vhlarr magnar!', PR 1.1): **a dark wizard opens with his own Delayed Blast Fireball (97, 48 on a save) on the back line; Power Word Stun on him first stops it ("IS STUNNED")**; Silence and Hold Person failed on him (Mirror Image, saves), and hitting him zaps the hitter (24): Dispel Magic first.
- DQK *seen* (Player 548, same fight): **draconians aren't persons: Hold Person shows no TARGET on them**; a Delayed Blast on a knot clear of the party (r^2 <= 10) killed 5 of 6 (bozaks explode, an aurak goes mad).
- *code* (DQK b19 8C8A, 925D; Player 549): the Thenol palace's egg ceremony runs on a step count (255 steps a stage, two stages) and some scenes (the urchin seller's at the gate) jump a stage at once: read the timer's bytes before side trips, and go to the gathering soon after Grunschka.
- DQK *seen* (Rematch 23, the Player's 'Vhlarr magnar!' at PR 1.2, Players 547-548): **a row under 2 whose low rating comes from one caster is won by the opening on that caster and lost without it** (lost twice, then won with nobody down after Power Word Stun on the dark wizard); without him the row rates 6.1. The PR tool's own opening doesn't pick Power Word Stun.
- DQK *code* (b19 AB4B, AC6B-AC8C; Player 550, the Thenol palace): **a guard post's answer depends on the egg stage**: once the urchin seller's scene moves the ceremony on, the inner post goes dead and the outer posts attack: see the King and the Queen before buying the urchin.
- DQK *seen* (Player 551, the Thenol palace's bottom corridor, the draconian mob b20 9FE5): **six auraks are the fight**: they Dimension Door into contact, cast Lightning Bolt (one bolt hit a mage twice, 28) and Charm (SIR and BAND turned), and a "killed" aurak rises again at 20 HP; two Delayed Blasts killed 13 of the rest and still lost. Minor Globe did not stop the Charm. Plan the auraks first (Death Spell, Hold Monster, Power Word Stun), not the crowd.
- (DQK) A mage with a foe beside it has no CAST on its bar: step the casters out of contact before their turn, or use a wand (USE stays). *seen* (Player 552, Thenol palace patrol, LUNA beside an enchanted sivak)
- (DQK) An enchanted sivak (AC -6, 63 HP, 2d8/2d8/4d8) kills a 79-HP fighter in two rounds: Power Word Stun or Hold it first, never leave it to auto. *seen* (Player 552, palace patrols: SIR, then BOO killed)
- (DQK) Enchanted sivaks shrug off Hold Monsters and Power Word Stun, and explode when killed (fire twice on all within ~2 squares, 59 to an adjacent cleric): kill them with the weak 3+ squares away, Magic Missile for the last hits. *seen* (Player 553, Thenol palace corridor patrol 26,25)
- (DQK) Enchanted bozaks take no Fireball or Magic Missile, and zap whoever hits them in melee (24-34 a hit): only fighters with full HP, the cleric curing behind. *seen* (Player 553, palace patrol 18,25)
- (DQK) Enchanted bozaks ignore Hold Monsters too, but a cleric's Dispel Magic on one (IS AFFECTED) ends its zap: dispel each first, then all the fighters hit it; keep the weak off its square when it dies (it explodes on the adjacent, 13-21). *seen* (Player 554, palace patrol 16,25)
- (Gold Box) A caster damaged earlier in the round has no CAST on the bar that round (the spell can't be started): after a surprise volley, the unhurt casters act first. *seen* (Player 554, palace patrol 16,25)
- (DQK) A plain aurak killed goes mad (20 HP again), killed again it rises in a new form that weapons can't hurt and that zaps the adjacent: keep the weak off it, and Death Spell doesn't kill auraks. *seen* (Player 555, the corruption gathering)
- (DQK) Ice Storm hurts enchanted baaz and enchanted bozaks (19 each) where Fireball and Magic Missile don't. *seen* (Player 555, the corruption gathering)
- (Gold Box) A scroll must be readied before USE casts from it in camp; the target cursor starts on the caster. *seen* (Player 555, BOO's Heal scroll)
- (DQK) After the corruption gathering's second wave you have 17 steps to reach the eggs, and ENCAMP in that time loses them at once (the on-rest script runs on ENCAMP): heal and save before the gathering, not after. *code* (b19 80E6, 21:8952; Player 556, the save bytes)
- (DQK) An aurak's "new form" takes nothing from weapons, Flame Strike or Dispel Magic, and explodes on its own after about two rounds: step everyone off its squares and wait. *seen* (Player 556, the gathering's wave 1)
- (DQK) A dark wizard (Thenol palace) opens with Mirror Image: a single-target spell (Hold Person) only takes an image, and a Delayed Blast aimed on his square gave him no damage line; his own Delayed Blast at the end of round 1 killed two of a party at a third of its HP. Meet him only with full HP, and stop his cast before his turn (Power Word Stun, as at 'Vhlarr magnar'). *seen* (Player 557, the eggs, 19:A413)
- (DQK) In the Thenol palace the gong stops every rest on the dungeon and the first ring, but not on the second ring or the inner palace (the on-rest script tests the level, [019B] >= 3): climb to the second ring to heal before the gong. *code* (b19 80A5/A948; Player 558, seen: FIX at 14,0 uninterrupted)
- DQK: a two-handed weapon (the Footman's Dragonlance) won't READY while a shield or another weapon is readied, and says nothing: unready both first (SIR's AC -9 -> -5); an item scroll (Prot Dragon Breath) must be READIED before USE. *seen*, Player 559, the palace dungeon.
- DQK: the gong's 4 black + green dragons land mixed into the party (every caster touched); a round-1 Meteor Swarm aimed at an EMPTY square two off the green (31,11, no ally within dx²+dy² 10 of it) put all four meteors on the green (24+22+26+26: dead) and three on a black; the Footman's Dragonlance killed a black in one blow (133, 110). Won in 2 rounds, 1 try. *seen*, Player 560 (run player_561), palace dungeon 3,24.
- Meteor Swarm (Pools engine, likely DQK's too): four meteors each land on or beside the aim; each hurts what lies on its path from the caster (10d4, no save) and a 1-square blast round its landing (10d4, save half): check the path's squares as well as the blast's. *code*, Talonius' Pools rebuild (magic.pas SpellMeteorSwarm), Player 560.
- DQK: the SCROLL OF PROT DRAGON BREATH covers its reader only (effect id 73, 4 rounds left at the fight's start after one camp: AXEL alone in `dqf status`); read it in the doorstep camp last, on the member the breath will find. *seen*, Player 560 (run player_561).
- DQK palace: a lone 19th-level Thenol priest (56 HP, AC 5) died before its first turn to two Magic Missiles (27, 26) and one cleric's blows: against a lone high-level caster in contact, at-once spells and melee in round 1 leave its Destruction no turn (*seen*, Player 561, the crazed cleric P20).
- *seen* (DQK, palace P22, Player 562): a 20th-level DARK WIZARD with Iron Skin takes 0 from a first blow and his Delayed Blast went off at once on his turn (no delay to break); against him the party's round 1 needs fire resistance up before the trigger, not a race.
- (DKK) Vingaard's dream walk: from the LIT CANDLE (4,9) go south, then only through red doors (kinds 5 and 14; any other door ends it, WHISPERS FADE AWAY.); after nine red doors the hiding man is at 12,11 (31 steps from 4,10, the town wraps 9,15 to 9,0); the two bars on the way fight one time in three at night whatever you choose, so walk it rested. *code* *seen* (Combat 220, ECL1.33 0x81E2-0x83FB, 0x8895; DOSBox lab combat220)
- *seen* (DQK, palace P22, Player 563): **an enchanted aurak's new form (after it "RISES IN A NEW FORM" at 20 HP) follows the party and zaps 30-37 MAGIC a turn at range, and free-attacks anyone stepping away (19-39)**: walking away isn't enough; read HP every turn, cure or pull back whoever it zaps, never loop GUARD; Dispel Magic first strips a dark wizard's Iron Skin, so blows land and break his cast.
- In DQK's temples, stairs and 'events' with a facing test run when you press forward from the square, so a stair square is taken by facing its wall and pressing forward; a LOAD_FILES in the ECL is the wall art, not a new area (*code* + *seen*, DQK Hawkbluff, Player 566).
- *code* + *seen* (DQK Hawkbluff dungeon, Player 567): after the jailer frees Davik, LOOK inside his cell before leaving (it sets the flag that opens the cell door), and expect the jailer's ambush (8 Thenol soldiers, crossbow warlords) at 26,13 on the way out: Hold Person on the warlords, Fireball on an empty square past them.
- *seen* (Player 568, DQK Hawkbluff, the Davik patrol, 2026-12-24): **enemy priests cast Blade Barrier on the back line** ("IS CUT BY KNIVES", 35-39 a hit on the mages, twice in a round): Silence or Hold the priests in round 1 before anything else, and keep the mages apart so one barrier doesn't cover both.
- *seen* (Player 569, DQK Hawkbluff level 2, 2026-12-24): **Silence 15' aimed at one of two adjacent enemy priests aborted the other's Blade Barrier although the target saved** (aim at the knot's middle); a 15th-16th mage's Magic Missile (27-36) kills a 56-HP Thenol priest in two casts and breaks a cast in progress. **A `dqf auto` hand-back for a member under 1/4 means stop and take over**, never re-run it in a loop (SIR at 19 led to two deaths).
- *seen* (Player 570, DQK Hawkbluff H24): a 20th-level dark wizard under Globe of Invulnerability is stopped in round 1 by Power Word Stun (7th level, no save at low HP); open with it before a Delayed Blast on the knot.
- *seen* (Player 571, DQK Hawkbluff H24's chase, 2026-12-24): **a chain of set fights with no rest between (the generals, then two bakali fights) carries the HP over: heal everyone before the last foe of each fight dies**, and keep a blast each for the last one; fight 5 was lost entering with three members under a third.
- *code* + *seen* (Combat 221, Death Knights' tunnel west of the High Clerist's Tower, ECL2.49 7,11, DOSBox): at SIR GARREN, TAKE SWORD avoids his fight (DAMAGE 5, 2, 6: five 2d6 attacks at random members, two hit here; 50,000 XP to the party, DURFEY shatters the sword); at Soth's bolt WATCH or DODGE AWAY sends DURFEY in front of it if he is in the party (8d6, he lived with 48 of 80), LEAP IN FRONT asks WHO WILL TAKE THE BLAST?; at the pallets ATTACK then YES is a fight with Lord Soth himself.
- *seen* (Player 572, DQK Hawkbluff H24, 2026-12-24): **a cleric's Hold Person reaches about 5-6 squares**: from 28,14 and 28,12 no foe on rows 6-7 had a TARGET (BAND from 25,11 reached 24,6): step in before casting, or the spell is aborted and the turn lost; the arena's walls aren't on the tool's map (AXEL's walk to the wizard was refused twice: read the picture).
- (DQK) A Delayed Blast Fireball can find no TARGET on an empty square that looks in reach (Hawkbluff chase fight 4: every row-15 square from 25,11, though 23,15 took LUNA's from 26,11): try the dry aim first and fall back to a foe's far square (a 2-square foe's 2nd square kept BAND outside). *seen* (Player 573, runs/player_574/f4.log)
- *seen*: DQK Meteor Swarm drops its blasts along the line from the caster to the aim, not around the aim: keep every member off that line (Player 574, Hawkbluff chase fight 5: SIR on the diagonal took all four).
- *seen*: In DQK, Escape after a step in a fight can undo the move (the free blows already taken stand); end a move with DONE, which keeps CAST on the menu (Player 574, Hawkbluff chase fight 5).
- *seen*: A member at 0 HP shows no spells in camp; once a cure raises them, their own memorized cures are back: raise the clerics first, then let them cure the rest (DQK, Player 575, Hawkbluff).
- *code* (Dark Queen, Hawkbluff, Player 576, block 28 8412-8474): on alert the fortress drops iron gates on its dungeon stair only; the other stairs still run, so a level that looks cut off has a second way down: read the stairs table before calling it.
- *code* + *seen* (Combat 222, Silver Blades' Death Spell, rebuild's SpellDeathSpell and DOSBox, the commander's fight): **Death Spell kills only what its 4d20 x 2 budget pays for, in the 3 x 3 round the aim**: a level 0-1 foe costs 1-2, 2-3 costs 8, 4-5 16, 6-8 20, **9 and up never dies**; aim it at packs of low-level foes, not at bosses (a budget of 36 took one level-8 BC TROOPER).
- *code* (Combat 222, Silver Blades' rebuild, effhndlr.pas): **an umber hulk gazes (confusion 1d10 + 2 rounds, save vs spells) only when it starts its turn beside you; a pyro-hydra breathes 8 fire (half on a save vs breath) from round 2 at a target beside it**: meet hulks with ranged attacks and strike first rather than standing next to them between turns.
- *seen* (Player 579, DQK Blackwater Glade G7, 2026-12-24): Thenol fanatics and warriors are UNAFFECTED by Hold Person (all three of three): don't spend Holds on Thenol troops; Fireball needs a foe under the cursor for TARGET (an empty square has none).
- *seen* (Player 580, DQK Blackwater Glade G7, 2026-12-24): **a Blade Barrier cuts every round where you stand** (BAND 28 + 42 on the cast, 40 at the next round's end while she GUARDed): a member caught in one steps out on their turn, even at a cost; and in DQK a member who DELAYs has no CAST when the turn comes back (seen once): DELAY only those who will fight.
- *seen*/*code* (Player 581, DQK Tremor's lair): a Blade Barrier cuts each round where a figure stands, not only on a step: move a member out of it at once; a set fight's skip by edit can be done in the running fight (foes' status, HP and in-play bytes) so the game's own win runs the rest of the event.
- *seen* (Player 582, DQK after Tremor's lair, 2026-12-24): **an NPC has no TRADE** in VIEW ITEMS (GRUNSCHKA's bar: RDY USE DROP HALVE JOIN EXIT): make room on a party member before a TAKE, or the find stays with the NPC (moved by edit, card 20); a member with 16 items is greyed at TAKE (SIR at the vorpal blade).
- *seen* (Player 582, DQK Clematra's lair): **the Ring of Wizardry, once READY, opens new 5th-level slots at once** (LUNA mage 16: MEMORIZE showed 0 0 0 0 5; memorized Hold Monsters x2, Cone of Cold x3; learnt in a 12-hour rest): ready it, memorize, rest; spells already in memory stay.
- *seen* (DQK Player 585, Bai'or B12): a fled dragon stays on the map but can't be targeted; the game then asks CONTINUE BATTLE?, and NO ends the fight as won.
- After every trade or new item, VIEW each fighter: DAMAGE 1D2+n means no weapon is readied (an NPC's traded gear isn't readied by itself); in DQK the battle axe is two-handed, so no shield with it (*seen*, Player 586, GRUNSCHKA in Bai'or).
- *seen* (DQK Player 587, Aldinanachru A2): an enchanted aurak after its 1st death comes back at 20 HP and every blow and Flame Strike does 0; a Magic Missile then killed it and its blast killed AXEL (56 HP) and took SIR 95 -> 9. **Before the shot that ends it, step every member off its eight neighbours** (a member's move costs a turn: plan the round).
- *seen* (DQK Player 587, Aldinanachru): gnome thieflords are UNAFFECTED by Hold Person (3 of 3); Fireball at 4+ squares off the party's row is the tool (two Fireballs: 11 of 15 down in round 1).
- *seen* (DQK, Player 588, Aldinanachru A2): an enchanted sivak's death blast reaches members 2 squares off (mages behind the line took 14-24): finish enchanted sivaks with Magic Missiles from range, nobody within 2; and a member hurt earlier in the round has no CAST that round, so cures go in before an area spell lands.
- *code*/*seen* (Combat 224, Death Knights, Kalaman's blue dragons and Vingaard's hall): a cleric's TURN is on the fight menu only when the fight has undead in it (Pools' and Krynn's rule); training is free in any hall that trains, so train each member as soon as the name turns light magenta: a mage then picks one new spell (the list opens on its last line).
- *seen* (DQK Player 589, Aldinanachru A2): the live edit (status 6, HP 0, in-play 0 on every foe at the first member's turn) works on a scripted two-part fight: part 1 fought, part 2 edited, the game gives its own XP and runs the rest of the event; read an area's Cluebook Resting line before the first camp there, not after.
- DQK *seen* (Player 590, Aldinanachru A38, guest level 1,9): **two dark wizards with an enchanted-draconian mob open with two Delayed Blast Fireballs on the bunched party before our 2nd member acts (91 each, 45 on a save)**: four dead in round 1. Resist Fire (and the ring) on the casters before stepping in; training's new slots aren't filled by FIX: memorize them first.
- DQK *seen* (Player 591, Aldinanachru A38 try 2): a dark wizard's DBF can land as the fight opens, before any member's turn; every member it hit had no CAST and no MOVE that round (AIM USE GUARD QUICK DELAY VIEW SPEED END): Resist Fire in camp halved it (23 vs 46), but round 1 had no spells to stop the 2nd wizard.
- DQK *seen* (Player 592, for the Coach, the Lead's 20:22): three findings under A2 and A38's losses: (1) the game's start formation bunches the party, so one DBF or death blast catches everyone; (2) a member hit before his turn has no CAST (or MOVE) that round; (3) the casters' answers (PWS, Silence, Hold) need an unhurt turn: plan round 1 on what needs none (wands, items) or buff in camp (Resist Fire, Resist Cold: DQK clerics have it; Fire Shield on mages) right before the trigger.
- DQK *seen* (Player 593, Aldinanachru inn): **a memorized spell can be dropped in camp to swap it:** cast a combat-only spell in camp and answer CAN'T BE CAST HERE... LOSE IT? YES (the slot frees); a cure cast on a member at full HP is spent too (IS FULLY HEALED). Then MEMORIZE and rest.
- DQK *seen* (Player 593, A39 fight 1): **don't melee a foe under Fire Shield:** the dark wizard's shield returned 32 and 36 to the attackers (SIR 50 -> 18, AXEL to DYING); kill him with spells (DBF, PWS, PWK) or Dispel the shield first. PWK's reach is about 4 squares (*code*, the Pools rebuild: a quarter of the level range): AIM before casting it; an aborted spell is spent.
- *code*/*seen* (Combat 225, Death Knights, Vingaard's hall; GAME.OVR 0x19DA5, DOSBox lab combat225 f/h02): KNIGHT CHANGE ORDER costs a knight level when his experience is under the new order's total for his level (a Crown 7 needs 175,000 for the Sword, a Sword 7 200,000 for the Rose), with HP lost: change orders only once the experience is there; training past name level gives fixed HP (fighters and knights +3, clerics +2, mages +1 from 12), so Constitution stops mattering there.
- *seen* (DQK, Player 594, Aldinanachru A39): Dispel Magic aimed AT the foe caster's own square strips his Fire Shield ("IS AFFECTED"); it reaches about one square from the aim, so an aim beside him misses him.
- *seen* (DQK, Player 594): enchanted auraks ZAP for ~39 magic and a killed one can rise again (GOES MAD): keep fighters above 40 beside them; Hold Monsters failed on all four draconians.
- DQK: never melee an enchanted bozak (it zaps the attacker 16-34 a blow) and keep everyone 3+ squares off one about to die (it explodes 14 within 2): kill it with Power Word Kill or spells from range. An enchanted aurak's turn is a 32-35 zap, so a fighter under 40 anywhere in its reach is in danger, not only in contact. *seen*, Player 595, Aldinanachru A39 try 3.
- DQK enchanted auraks (Aldinanachru A41) shrug off Magic Missile, Power Word Stun, Power Word Kill and Death Spell: only blows hurt them (AC -8); spend the mages on the dark wizard (PWK kills him at 37 HP) and keep them 3+ squares from a dying sivak's fire burst. *seen*, Player 596, run player_597 a41.log
- *seen* (DQK, Player 597, Aldinanachru A41): an enchanted aurak killed twice RISES IN A NEW FORM (20 HP, blows do 0) and 2-3 rounds later, on its own turn, EXPLODES for 67-78 magic on every member adjacent (2 away: nothing); the last form still zaps 29-45 and follows: step everyone 2+ away the moment it rises and keep a Heal for whoever is walled in. Mages under Globe of Invulnerability / Minor Globe took none of the auraks' fireballs.
- *code* + *seen* (Death Knights, Combat 226, GAME.OVR 0x36602; DOSBox lab combat226): fighters, paladins and knights get 3 attacks every 2 rounds from level 7 and 2 a round from 13, rangers 3 / 2 from 8 (set at training); a cleric of god 3 trains to one better THAC0. A fighter at 12 is one level from twice the blows.
- *code* (DQK.EXE 0x6FDD, Strategist 11): **"enchanted" draconians are magic resistance** (record byte +204: kapak 60, bozak 70, sivak 80, aurak 90): a spell fails on d100 <= MR + 5 x (11 - caster level), so level-17/18 casters lose 1 in 4 (kapak) to 3 in 5 (aurak) of their spells before the save; weapons all hurt them; plain draconians (MR 20-30) take every spell.
- *code* (DQK.EXE, Strategist 11): **Death Spell never kills over 8 HD and Power Word Kill only max HP 11-60** (no sivak or aurak); an enchanted aurak's first death wipes its memorized spells (kill each once early: no more DBF or Meteor); its last form explodes for 16d8 on the 8 squares round it, its own side too, and zaps one adjacent enemy 8d8 a turn.
- *seen* (Player 600, DQK Tower of Flame tool room): against a crowd of giants, Hold Monsters (4 targets each) is the round-1 tool: 8 of 12 giants, ettins and giant shamans held over three casts, each then slain in one blow; Power Word Kill reaches only 3 squares, so it can't take a caster at the back.
- *seen* (DQK, Coach 42, coach3 lab t2, 2026-12-25): **leaving a spell's aim (EXIT, ABORT SPELL? YES) uses the spell up** (LUNA's 6 Magic Missiles: 3 cast, 3 aborted, all marked cast): before CAST, make sure a foe is in range and in sight (the weapon's AIM panel shows it); a missile at a foe out of sight is a spell lost.
- Tower of Flame: the staircase square's stairs are its flaming wall: step into it (Resist Fire first); level 1's landing zone leads only to the gnomes' ladder up, and level 1's ring (siege ports) is reached by level 2's shafts (*code*, Player 602, ECL 41).
- Dark Queen, the Tower of Flame (*seen*, Player 603, fight 14, 2026-12-25): **an aurak's 2nd death leaves it standing at 20 HP, untouchable (blows hit for 0); about 2 rounds later it blows up on its 8 neighbours.** Walk everyone 2+ squares away and GUARD; plain sivaks, bozaks and auraks in a knot die to one Fireball each (2 Fireballs took 5 of 12 in round 1).
- *seen* Fire creatures (DQK Tower of Flame, fire elementals, fireshadows, salamanders): Fireball does nothing; Cone of Cold, Ice Storm and Magic Missile hurt them; keep melee weapons readied (bows barely scratch them); a cleric can't ready a bow. (Player 604, L1 18,27)
- *seen* Beholders (DQK Tower of Flame, Player 605, 2026-12-25): a bow can't fire at range 1, but readying by VIEW ITEMS in a fight costs no turn: carry melee readied and swap to the bow only when none is adjacent (melee 17-20 a blow, arrows 4-11); four beholders FEAR three members in round 1 and a death ray killed one in round 2: four at once is a fight for the edit, one at a time is winnable.
- *seen* Dark wizards (DQK Tower of Flame L2, Player 607, 2026-12-25): Power Word Kill slays one (37 HP, through Globe and mind blank) at range up to 4; Power Word Stun stuns one at 5; a mage's Fire Shield (cold) took nothing from three Delayed Blast Fireballs, so shield the mages and kill or stun every wizard before round 2 (the one left alive casts a DBF each round).
- Dark Queen, Tower of Flame L2 (*seen*, Player 608): the fire ambushes at 11,6 / 11,7 (3 fire elementals, 4 fireshadows) fall to `dqf auto`; green fire stays on after the fight: heal whoever has it before walking on. Cross flaming walls with Resist Fire up (1-12 each otherwise).
- Dark Queen, Tower of Flame L2 (*seen*, Player 609): the square 9,8 is a fire platform to level 3 when entered moving east; a rest interrupted the same way after a reload: take a step out and back before resting again to change the roll; Power Word Kill slays a Thenol priest (56 HP) at range 3.
- Death Knights, Vingaard (*code* ECL1.33 0x8878-0x88E8, *seen* DOSBox, Combat 230): in a bar at night every TALK or DRINK that matches a 1-in-3 roll starts a fight (YOU DO IT TOO LOUDLY: six rogues, a warrior, a mage, a wizard, far off); by day the bar is safe.
- *seen* A blue dragon's lightning breath (DQK) runs along a line and did 80 to each member in it (BAND killed at 66 HP): keep the clerics full and off any line from a blue; Hold it first (Player 610, the dragonloft).
- A Gold Box search for a hidden lever can roll each member's thief skill: a party with no thief can't pass it, and here each miss called a dragon fight; check the roll in the script before retrying by reload (*code*, DQK ECL 42 A0BB, Player 611).
- *seen* (DQK Player 613, Tower of Flame L3 event 1) An enchanted sivak's death Meteor Swarm hits an adjacent member up to four times (BAND 65, AXEL 56 to 0) and 1-2 times at range 2 (10-14): only full-HP fighters next to a sivak at its last hit, casters 3+ away.
- *seen* (DQK Player 613, Tower of Flame L3 event 1) One Fireball into a knot of 12 enchanted draconians killed 6 (traags, the kapak, a plain bozak): their death blasts chain on their own side, so the knot before contact is the target, MR or not.
- *seen* (DQK Player 613, Tower of Flame L3 event 1) A set fight can be two waves with no camp between (draconians, then fire giants, golems, shamans and mages): keep the big spells and the cures for wave 2 (no save between the waves); read the fight's ECL for a second COMBAT first.
- Death Knights, the map of the lands (*code* ECL1.17 0x8E44-0x8E87, *seen* DOSBox, Combat 231): TALK to humans in the distance succeeds when d100 beats 105 - 3 x the party's highest Charisma (18: about half the time), and a success gives 1000 XP each and maybe a rumour; TALK to monsters, or WAIT, is a 50% pass; dragons always attack on WAIT. FLEE escapes on a d100 of 20 x the difficulty or more.
- *seen* (DQK Player 614, Tower of Flame L3) Resting on the lava floor of level 3 draws "creatures of flame" (fire elementals, minions, fireshadows) nearly every time: three of three rests and FIXes at 21,6 and 18,4 were broken; each wave falls to auto (6,600-7,600 XP), but bring the mace of disruption and heal green fire after.
- *seen* (Player 615, DQK fight 28): enchanted draconians that hold their ground in knots die to one Fireball a knot (17th-18th level: 27-76 a foe, MR 40-80 resisted none of three casts); don't step a weak member away from an adjacent sivak (its free attack): heal in place instead.
- *seen* (Player 616, DQK Tower of Flame fight 30): against several enemy casters a Delayed Blast Fireball in their first turns takes CAST from every member it hits for that round, so a round-1 plan built on delayed casts can fail before it starts; buff for it at the door, and keep instant spells (Magic Missile) and melee as round 1's fallback.
- *code* + *seen* (Coach 43, UA lab, 2026-12-25): in Unlimited Adventures a design sets rest per zone (forbidden, or a wanderer chance per period); where rest is forbidden the camp bar has no REST and no FIX, so heal before entering such a zone (Heirs' Fire Pass forbids rest throughout); the safe zones are named in the area files ("resting", "rest area", "safe zone").
- *seen* (Player 617, DQK Tower L3): a wandering fight on a full-auto loop: when the tool hands back (a member low, a new effect), act by hand at once; re-running auto through hand-backs lost a black patrol (two dark wizards' DBFs) that one careful round would have saved.
- (Dark Queen) *seen* (Player 618, Tower fight 43, 2026-12-25): **an aurak killed once goes MAD and rises in a new form that took 0 from blows and Magic Missiles, then bursts for up to 74 on each member beside it**; step members away from a risen aurak, and kill bozaks only when nobody low stands beside them (a bozak's burst: 34).
- *seen* (Player 619, DQK Tower of Flame, the arch level 9,24): a camp beside the shaft there was broken by fire creatures flying up it (3 fireshadows, 2 minions, 3 elementals; 'FLAMING CREATURES FLY UP THE SHAFT NEXT TO YOU'): camp away from the shafts, and fight such a camp with no Fireball (`--fb 99`).
- (Dark Queen) *code* (Player 620, ECL 66 the Abyss, 2026-12-25): A1 (Raistlin's torturers) runs its COMBAT with mage spells blocked by the chains ([0002] = 1, 'WORDS FAIL THE MAGES'): plan it with the clerics' spells and weapons only; after he's freed don't rest, go straight to the portal (a step counter ends the game at 255); the Thenolians: SAY NOTHING avoids the fight; the dragons: TAKE COVER passes 2 times in 3.
- DQK's Dark Queen chamber (ECL 67): no fight to win; the way out is CREEP, WAIT, THROW STONE with your strongest/toughest member (not the most dextrous: a DEX 19 cleric missed, STR 18/CON 19 GRUNSCHKA hit; two misses = the doom ending), RUN TO THE PORTAL, WAIT, JUMP; ATTACK anywhere = death. *code* + *seen*, Player 621 (run player_622).
- *seen* (DQK, the five-headed dragon, Player 622 2026-12-25): a hasted Footman's Dragonlance wielder at full HP (damage = his HP) kills a head a blow: four heads in one turn; keep the casters out of bite reach (a head bites twice for ~20 each).
- (Unlimited Adventures) *seen* (Coach 45, coach_ua lab, GEO005 3,17's Dutiocs fight, 2026-12-25): **the allies a set fight brings (Sir Dutiocs, two road guards) take their turns at the member's menu like the party: plan and move them as members**; trees in an outdoor arena don't block (a member stepped onto a tree square for one move), so the walk-in goes straight; with 0 moves left UA waits on MOVE LEFT = 0 UNDO DONE (DONE goes back to the menu: then attack or GUARD).
- *code* + *seen* (DQK, the Tower of Flame after the dragon, Player 623 2026-12-25, GLB block 44 8654): a chasm's JUMP? prompt asks only once (flag [009C] bit 2); after a NO, the next walk into any chasm wall drops the party a level without asking (light damage). Route round chasms by hand once you have declined one.
- *code* (DQK, the Grathanich chase, Player 623, block 44 9684): at the Dark Queen's mirror, LEAVE at the first TALK/SMASH/LEAVE is the only no-fight answer; once her speech has started, every choice ends in the beholder/death-dragon fight. The chase's gate flag is set as soon as the parley begins, so LEAVE costs nothing.
- *seen* (DQK, Player 624, the iron flower): enchanted draconians are UNAFFECTED by Hold Person (all three targets), but fire spells land in full (Delayed Blast 85 on a sivak, Fireball kills baaz and kapaks): open with area fire, not holds.
- *seen* (DQK, Player 624): a dying enchanted sivak EXPLODES like a fireball on everyone near it (10-32 HP each, members three squares off too): kill sivaks with spells while they are away from the party, or with one fighter alone beside them.
- *code* (Player 625, DQK blocks 44/43): from the iron flower to block 43's dragons fight (9363) is one script with no save point: buff and heal before the flower as for two fights in a row. DQK's last fight (palace 9C1D) has no won/lost branch, and its DAMAGE lands before COMBAT: start it at full HP.
- (Unlimited Adventures) *seen* (Coach 46, coach_ua lab, GEO008 10,14's snake nest, 2026-12-25): **an indoor arena's walls run as diagonal bands; the half squares on the near side are open ground** (members stood and stepped on them; the full and far half refused); outdoor trees cost double moves (CKIT's terrain table). Six poisonous snakes killed a level-7 thief (HP 56/56 to DEAD) in the first two rounds where uapr rated the fight 71 to 1 (poison not counted): Slow / Neutralize Poison ready, and the thief behind, before a snake nest.
- (Unlimited Adventures) *seen* (Coach 47, coach_ua lab, GEO008 10,14's snake nest, 2026-12-25): **the nest is a set surprise fight (e33: distance 0, surprise) and the snakes' bite is save-or-die poison (effect 64): their free round killed BARBARUS and CLARANA (of seven) before anyone acted**, though uapr rates it 5.1; go in with Neutralize Poison or a Raise Dead in reach, or not at all (the fight is optional: the stair east is the reason to be there).
- *seen* (DQK, Player 626, the last fight): read each fighter's readied weapon on the door save's sheet, not from memory: a weapon can't be readied in combat (VIEW, ITEMS, RDY did nothing), and an NPC can stand there with none; Dragonlances against dragons (80 = the wielder's HP, one blow).
- *seen* (DQK, Player 626): Resist Fire halves the palace explosion's DAMAGE (14 instead of 32: it is fire); a blue dragon's lightning breath does 40 through every buff we had and killed a cleric at 82 HP, hurt by the round's fireballs, in round 2: cast the lightning protection or spread before the blues act.
- *seen* (DQK, Player 626): the 'free slots' tool line matters: at the last door every caster had empty levels (Meteor Swarm, Delayed Blast, Heal); CAST a useless spell in camp, LOSE IT? YES, then MEMORIZE and rest frees them too.
- (Unlimited Adventures) *seen* (Coach 48, coach_ua lab, GEO008's halls, 2026-12-25): **a multi-class member trains every class with a level waiting at any hall that trains one of them** (a cleric / magic-user: both levels at the road guards' hall, which trains no clerics); a demihuman at its race's limit in the hall's only class is refused there ("NOT ENOUGH EXPERIENCE"): take it to a hall for its other class. `uasheet gate` names the halls.
- (Unlimited Adventures) *seen* (Coach 48, coach_ua lab, the snake nest with a lab override, 2026-12-25): **a turned undead runs off the field and gives no XP** (all six turned: "EACH CHARACTER RECEIVES 0"); TURN shows on the menu only in a fight with undead, and once a member a fight. Turn when the fight is the danger; kill when the XP matters.
- (Unlimited Adventures) *seen* (Coach 48, same lab): **a troll (effect 216) rises at full HP 4-10 rounds after it goes down, dying or dead**; the fight ends when every foe is down at once: bring the last trolls down together, don't leave a downed one for later.
- (Unlimited Adventures) *seen* (Player 627, Heirs, GEO008 17,20, 2026-12-25): **the keep's chapel of Sune heals for nothing by day** (temple cost 0; Lunit Bdufe), and the inns in GEO005 / GEO006 (11,9, by the 12,9 teleport) are safe rest: with one cleric, heal there before leaving town rather than by FIX on the road.
- (Unlimited Adventures) *seen* (Player 628, Heirs, GEO011 17,12, 2026-12-25): **with every cleric at 0 HP, FIX heals nobody and a normal rest gives 1 HP a day**: rest about a day (`uac rest --hours 20`) so the clerics wake at 1 HP, then FIX heals the whole party in two passes; keep the clerics out of melee so it never comes to that.
- (Unlimited Adventures) *seen* (Coach 49, coach_ua lab, the snake nest with a lab override, 2026-12-25): **finish trolls with fire**: one downed by a Fireball regenerates to full HP but never stands; one downed by a weapon stands at full HP when its count (up to 13 rounds) runs out.
- (Unlimited Adventures) *seen* (Coach 49, same lab, six ghouls): **a ghoul's hit holds a human or half-elf who fails the save, and the next hit slays the held member outright** (4 of 5 non-elves held and slain); elves get no roll: front elves and a paladin against ghouls, kill them at range or TURN them, Hold and Sleep do nothing.
- (Unlimited Adventures) *seen* (Coach 49, same lab, six hell hounds): **a hell hound breathes fire every round** at one member for its level (7), half on a save, with a bite besides: a pack wears the party down fast; Fireball hurts them (fire did full damage to efreeti too).
- (Unlimited Adventures) *seen* (Player 629, Heirs, GEO011 22,17, 2026-12-25): **a rakshasa (AC -4, spells under 8th level void) shrugs off Hold Person, Stinking Cloud, Fireball and Magic Missile, and +1 weapons barely hit it**, while two of them Fireball the clumped party and Hold Person three; rate such a fight on weapons only, spread out before the door, and bring +2 or better weapons and Dispel Magic for the held.
- (Unlimited Adventures) *seen* (Player 630, Heirs, GEO012 11,15, 2026-12-25): **a blue dragon met at distance 0 can breathe lightning down a line in its first turn for about its full HP** (80: a 51-HP ranger killed, a 77-HP ranger dropped, try 1); the rating (4.0) misses it: start such a fight with the members off one line where the arena lets you, Magic Missiles first to cut its HP (the breath's damage), and a door save.
- (Unlimited Adventures) *seen* (Coach 50, coach_ua lab, GEO005 3,17 Dutiocs fight, 2026-12-25): **aborting a spell at its aim (no target in sight) ends the caster's turn**: the next combatant acted at once; a mage out of sight should walk or wait (DELAY) first, not cast and abort.
- (Unlimited Adventures) *seen* (Coach 51, coach_ua lab, GEO008 e33 nest with its turning penalty set to 3, 2026-12-25): **a fight event's "undead harder to turn" penalty is real in UA**: a cleric 5 who can't fail against undead 3 got NOTHING HAPPENS at penalty 3 (a paladin too), and turned 5 of 6 at 0; in the endgame's penalised undead fights (GEO010 e50 and others), plan on spells and +weapons, not TURN (uapr counts it).
- (Unlimited Adventures) *seen* (Coach 52, coach_ua lab, GEO008 e33 nest, undead 1, 2026-12-25): **the turning penalty comes off the cleric's column, and a penalty at or above the column means the cleric can never turn**: two members turning from column 3 at penalty 3 turned 0 of 8 (at penalty 1, 4 of 7). A low cleric in a penalty fight (the endgame's) should cast or fight, not TURN; uapr's TURN line already counts it.
- (Unlimited Adventures) *seen* (Player 631, Heirs, GEO012 8,19 and 10,12, 2026-12-25): **hill giant shamans Hold Person the front fighters and the giants then drop the held one to DYING** (twice in two fights, a 78-HP fighter); Magic Missile on each shaman first, and BANDAGE (on the bar of any member while one is dying) at once.
- (Unlimited Adventures) *seen* (Coach 53, coach_ua lab, GEO008 e33 nest with six efreeti, 2026-12-25): **an efreeti (effect 219) takes 1 less a die from fire, never under the dice count** (6d6 Fireball rolled 20: 14 to it, 20 to the members; 5d6 rolled 8: 5): a Fireball does about 70% to efreeti; against them prefer Lightning Bolt, Magic Missile or blades.
- (Unlimited Adventures) *seen* (Player 632, Heirs, GEO012 near 3,23, 2026-12-25): **two wandering basilisks stoned both magic-users in their first two rounds** (gaze, before the fighters closed); a wanderer fight with a gazer has no door: walk the cave's wandering zones with spells ready and a save at each won fight, and reload rather than walk on with casters stoned.
- (Unlimited Adventures) *code* + *seen* (Player 633, Heirs, GEO008 3,27 and GEO006 9,6, 2026-12-25): **after the second sibling's arm comes home, Heirs starts the kidnapping instead of giving the quest flag back** (Yemandra's e68: quest 4 = 1); Dazmilar's dwarf bars the door until Morudel is rescued (GEO015) and the council (GEO009 14,19) returns the flag: read the return chain (`uab square`) before walking to the next sibling.
- (Unlimited Adventures) *seen* (Coach 54, coach_ua lab, GEO008 10,14 nest, 2026-12-25): **Dispel Magic frees a held member, aimed at the member as a TARGET** (Hold Person's effect 52 gone, 'IS AFFECTED'; twice, once on a member already HELPLESS among six drow priestesses); keep one DISPEL MAGIC memorized against Hold Person casters, and cast it before the held member's neighbours' turns (a held member is slain in one blow).
- (Unlimited Adventures) *seen* (Player 634, Heirs, GEO015 17,13 and 18,12, 2026-12-25): **a set fight that opens with the foes in one knot at range is won in round 1 by two Fireballs on the casters with the fighters on DELAY** (Keremish's 22: all casters dead before a blow); **a distance-0 surprise start rated 4.9 still dropped a 97-HP, AC -8 paladin to DYING** (magician Fireball, MMs, Hold Person, rogues in contact): the rating misses the surprise round; buff at the door and keep BANDAGE ready.
- (Unlimited Adventures) *seen* (Player 636, Heirs, GEO011 22,4 and 15,3, 2026-12-25): **Heirs' drow priests and priestesses shrug off Fireball and Magic Missile** (two Fireballs on a five-drow knot: no drow hurt; MMs on priests: nothing), while driders take Fireball in full; against drow, spend the spells on buffs (Prayer, Bless, Mirror Image) and BANDAGE, fight in melee, and keep DISPEL MAGIC for their Hold Person (a held member was slain to DYING twice).
- (Unlimited Adventures) *seen* (Player 637, Heirs, GEO011 13,2, 2026-12-25): **a drow champion's Confusion turned three members into foes for the fight** (UA lists them on the enemy side; an auto-fighter attacks them): against a champion, close and hit him before his spell goes off (a hit while casting lost his next spell), and fight the rest by hand while anyone is confused; the fight ends with "CONTINUE BATTLE? NO" when only confused members are left.
- (Death Knights) *seen* (Combat 234, lab combat234, Dargaard Keep's gate ECL3.96, 2026-12-25): **the gate asks for a password: SPEAK and type DENISSA** (with Ariela's key cell [4C4A] set); NOTHING brings arrows on the whole party (5d3+3, half on a save: 17 and 8 here), and inside LENORE joins after the guards' fight (1750 XP each) and warns of the trap at 4,11.
- (Unlimited Adventures) *seen* (Coach 56, coach_ua lab, GEO008 10,14 nest with lab monsters, 2026-12-26): **UA's Hold Person asks up to 3 targets: TARGET each foe once, then one EXIT casts it on those chosen** (a foe chosen twice asks again; each chosen foe shows HELD or 'IS UNAFFECTED'); with fewer foes in sight the spell is not lost. And **a confused member stays on the foes' side for rounds after its confused turn**: don't strike it, fight on and cure it after.
- *seen* Never drop Stinking Cloud on a square your own fighters will step into (UA, Heirs GEO013 23,16, Player 639): an auto-fighting party walked three fighters into it and a fire elemental slew each helpless one with one blow.
- (Unlimited Adventures) *seen* (Player 640, Heirs GEO013 23,16, 2026-12-26): **foes plugging a wall gap shield what stands behind it: spend the area spells on the knots in sight and let the fighters open the gap last, then meet the big one (fire elemental) in the gap with the only weapons that hurt it**; UA's Fireball at dx2+dy2 = 10 from the aim did catch a member (MALTIER -20).
- (Unlimited Adventures) *seen* (Coach 57, coach_ua lab, GEO008 nest with lab monsters, 2026-12-26): **UA's Hold Person (and, by the Rule Book, Charm Person) takes only character races** (human, elf, dwarf, gnome, halfling, half-elf: the record's race byte): a bugbear, an efreeti, any race-6 monster is UNAFFECTED every time, a human thug with failing saves IS HELD; and a design file's own monster (Heirs' MONST101/102/108/109: Khulzond, mordroka, keremish, xelez-dar) fights with saves 0 and shrugs off Hold every time: spend Hold on the human and drow NPC foes only (`uapr` and `uaf cast` now say so).
- *seen* UA (Heirs GEO010 19,6, Player 641): an encounter marked once is spent by RETREAT: the party flees to the escape square and the encounter square then walks clear; a way past a set fight the party can't afford yet.
- *seen* UA (Heirs GEO010 19,11, Player 641): a bashed secret door can be one way (door from one side, wall from the other): read both sides' wall codes before going through, it may shut the party in a fight labyrinth.
- (Death Knights) *code* + *seen* (Combat 235, lab combat235, Dargaard Keep ECL3.96 0x9AD0-0x9C4E and 0x955E, 2026-12-26): **at YOU HEAR MANY VOICES CHANTING (11,2 going south) take ENTER, not LISTEN**: listening twice lets the clerics leave, and the altar is then bare (no fight's XP and treasure, no huge sword); ENTER gives the clerics' fight (4098 XP each, their gear) and then the TWO-HANDED SWORD at 13,3 (171 XP each).
- *seen* (Player 642, UA Heirs GEO010): when a zone's rest event is a hint text ("you would be more comfortable resting at the guest rooms in the southeast corner"), follow it: the safe zone was there (18,25 / 17-19,27), not on the square the text calls GUEST QUARTERS.
- *seen* (Player 643, UA Heirs GEO018 e12): a level drainer with two attacks a round at THAC0 12 hits AC -4 often enough to drain in round 2: keep only the lowest-AC fighter (AC -10) in contact and kill him with Magic Missiles from range; a class-built foe's in-fight AC comes from its items (VIDRUAND: record 1, fought at -7).
- *seen* (Player 644, UA Heirs GEO018 e39): AC -10 is no shelter from a high-level vampire caster (mordroka drained ILLIS at her first swing, round 1); a set fight that opens at distance 0 with drainers already touching members can't be won clean under 'a drain = a loss': one try, then the live edit
- *seen* (Coach 58, UA, coach_ua's nest with Heirs' Khulzond record): a member charmed or confused onto the foes' side counts as a foe: the fight goes on with every monster down until it wears off (no CONTINUE BATTLE); kill or disable the charmer first, and in UA a design file's character-race monster (saves 0) still takes a Fireball in full at times
- *code*, *seen* (Combat 236, Death Knights ECL3.81 0x844D-0x84E6, 0x85A3, 0x9490; DOSBox f/b70-b125): in Dulcimer, once the lich's body falls in its quarters (5,0), dig the garden mound at 2,13 (DIG? YES) within 40 steps or the lich re-forms and attacks with its minions; the spectre at the east gate (WILL YOU LISTEN? YES) says so, and Voice Wood stays barred until the phylactery is smashed.
- *seen*, *code* (Combat 237, Death Knights ECL1.32, DOSBox combat237 f/k13-k41): in Kalaman's bazaar don't answer CUT THROUGH? with YES: one cut through the stalls (VANDALS! THIEVES!) sets a flag ([4C0D]) and the next bazaar gate's knights arrest the party (12,5), releasing it at 10,13 hours later; walk the streets round instead.
- *seen*, *code* (Combat 238, Death Knights ECL2.50 0x8BBB-0x8E1F, 0x8F11-0x8F84; DOSBox combat238 f/p121-p128, q133-q168): in the Dragon Pit choose INTERROGATE before freeing Spark (his tip: Sir Karl is east, go south and double back), then FREE DRAGON; LEAVE lets the dread wolf break his neck. At the cave's open mouth (15,14) answer NO: climbing the slope only costs every member one 4d6 roll with no save.
- *seen*, *code* (Combat 239, Death Knights ECL3.98 0x9508-0x9596; DOSBox combat239 f/v221-v230): at Dargaard Keep's spiked doors (third floor, 7,6 facing S) the WHO OPENS THE DOORS? pick doesn't choose who the razors hit: DAMAGE 0xA0 picks a member by a die (10d3+1, a save to dodge); open them with every member healthy, or take Lenore's secret passage instead. TALK at the statues (10,11) leaves them standing, so they join Durfey's fight (LUMBER THROUGH): ATTACK them first to fight them apart.
- *seen*, *code* (Combat 253, Silver Blades: DOSBox combat253, DURGIN fighter 9 / thief 14 in the Vault fight; Talonius' Silver viewchar.pas UseItem): a thief over 10 can read a mage scroll in a fight, but 1 in 4 casts say OOPS!, end the turn and still use up the spell; aborting a scroll's spell at the aim spends it too. Leave scrolls to the magic-users when one can act.
- *seen* (Combat 267, Champions: DOSBox combat267 c2o3, c2p1, c2cw1, C2's fighters with black robe mages): when every member still on the party's side is down but a charmed one stands, the fight ends THE PARTY HAS FLED. with 0 experience and the downed members are gone from the party for good: kill or disable the charmers first, and don't leave a charmed fighter as the last one up.
- *seen*, *code* (Combat 268, Champions: DOSBox combat268 o16o, o16o2, the Duerghast arena's corpses; GAME.OVR 0x16162 -> 0x352E7 status 3): a turned undead leaves the field at once and is worth nothing; only those destroyed count (66 each where killing all thirteen paid 590). With the fight's experience in mind, a party strong enough to kill the turnable undead by blade earns far more by fighting than by turning; turn when the fight is the danger.
- *seen* (Combat 269, Champions: DOSBox combat269 w2b, mp2, dr; ours' sums exact, and Combat 268's rw1o2): a foe that flees and gets away takes its experience and its coins with it (Kernen's gate: six red dragons fled, 2050 each instead of 5326); finish off panicking dragons before they reach the edge
- *seen* (Combat 274, Champions, Jelek's F14 bodies and Gargath's first patrol, lab combat274 `c274f14`-`c274f14c`, `c274p0`; the rule Combat 268's): **in Champions a TURNED undead leaves the field and gives no experience; a DESTROYED one gives its full worth** (the same F14 fight: 2697 each with every foe killed, 2622 with both ghasts turned, 2582 with seven turned). TURN when the undead are the danger; when they are weak (zombies, ghouls) and the party wants the experience, fight them or wait for clerics high enough to destroy.
- *seen*, *code* (Combat 275, Champions: DOSBox combat275 `c275s32pg`, `c275s32r1`, Gargath's secret doors, ECL2.48 0x9BC6): in Champions a human finds a secret door only with SEARCH on; any other race has a chance without it and an elf the best (SEARCH adds to each), so put an elf first when looking for doors; and LOOK runs the square's search again without a step (C12's skeletons, `c275c12c`)
- *seen*, *code* (Combat 276, Pools: DOSBox combat276/pd `o_w3`, Kuto's gate then the sewer invaders; Talonius' Pools UseLeadership): in Pools a member left on QUICK is the player's again at the next fight (Pool keeps QUICK across fights): no need to clear it by hand, and no carrying a QUICK fighter into the next fight either.
- *seen*, *code* (Combat 278, Pools and Silver: DOSBox combat278/pd `o_rd4` k65 / `o_rd6` k81, sb `op/a27` / `op/b37`; Talonius' Pools AimTargetMenu): **a bow or crossbow gets no TARGET while any foe touches the archer, and a large figure (trees, umber hulks) touches the front row from two rows up**: put archers in the back ranks of the marching order (ALTER, ORDER) so they start out of reach; in Pools a crossbow's bolts are two item kinds (12, 74) and only one stack can be readied.
- *seen*, *code* (Combat 279, Pools: DOSBox combat279/pd `o_sp3`, ours `u_sp3f`; Talonius' Pools CastSpellCombat, cbtacts.pas's hit on a caster): **a cleric's CURE SERIOUS WOUNDS only BEGINS CASTING and goes off later in the round (any spell with a casting time of 3+); a blow on the caster before then loses the spell (ALWYN LOST A SPELL): cast it from behind the front rank. A Pools paladin of level 3+ with CHA 18 always takes charge of the party's NPCs (INT over 3), so they get the player's menu** (`o_ld1`, `o_ld2`).
- *seen* (Combat 281, Champions: DOSBox klab combat281 `b9`, `w1`, the Throtl Temple): the temple's clerics open with HOLD PERSON (in the surprise round too) and a skeleton or warrior next to a held member SLAYS HELPLESS him with one blow in the same round (AXEL GREASE twice): strike the cleric first, and keep the fighters with the best saves in front.
- *seen*, *code* (Combat 286, Champions: DOSBox klab combat281 `a4l`, Throtl's ZOMBIES AND RATS at 1,13; Talonius' Silver EclSetupMonster, read only): **LEAVE doesn't escape: the party steps back a square and the ten rats fight at once, standing beside the party** (a fight's distance is fixed where the figure first showed, a step back doesn't buy room); ATTACK brings the five zombies too, so LEAVE is the lighter fight (10 rats, 15 XP each either way).
