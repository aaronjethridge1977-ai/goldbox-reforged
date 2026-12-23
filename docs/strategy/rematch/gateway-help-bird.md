# HELP BIRD (Gateway to the Savage Frontier): the first fight we skipped, studied again

Rematch 10, the Fight lane, 2026-12-23 13:46-14:09, for Jeremy. Steps 1-5 from `fight-lane.md` ("Each set fight").
**Not fought yet**, as you asked. I looked at the fight in my own Gateway copy (`~/gbr/player_lab/rm1/gwroot`,
DOSBox on :98), loading the door save from before the edit (`gw265_star`, slot E), four times.

Where each fact comes from: *seen* = seen in DOSBox this run; *record* = read from the game's monster files
(MON6CHA / MON6SPC, records 40 and 55, the ones ECL6 block 21 loads at 0x91E6 / 0x91ED); *log* = the Players'
fight logs (`p264-p266/gw26x/fight_bird*.log`) and README; *rule* = what the special's code number does in Curse's
engine (Talonius' Curse reconstruction, read only). Gateway has no reconstruction of its own, so every *rule*
line is a strong guess until it's seen in Gateway.

## The short version

We lost nine tries because **our fighters can hardly hurt a shambling mound**, and every plan sent them in to
finish the mounds. A mound has **AC -4** on the game's own panel. If Gateway follows Curse's rules (its codes look
exactly like Curse's), **weapons also do half damage** to it. A mound that hits with both arms **swallows** a member
and hits him for 2d8 twice a round, about 18, until one of them dies. The snakes were the smaller danger, but
**a bite paralyzes**, and a paralyzed member dies to one blow (that's how Amber died).

What was missing, besides Stinking Cloud's range: **the two damage sources that ignore AC and the halving (Magic
Missile and helpless kills), a cleric spell made for the snakes (Snake Charm, never memorized), the fighters
switched off QUICK in the save, and about half the gear we had skipped.**

## 1. The field and the foes

**The field** (*seen*, four loads): a forest, 50 x 25 squares, with **trees in new places every load**. The party
always starts in two rows at x 26-30, y 13-14, and the foes in the north-west corner, x 13-22, y 0-5. Starting
range 9 to 18 squares; in one load of four, none of our casters could see a foe at the start. A river cuts across
the north-east corner. Each mound takes up two squares (one wide, two tall); each snake takes up two squares across.

| Load | Snakes | Mounds | Casters who see a foe at the start |
|---|---|---|---|
| 1 | (17,2) (14,3) (18,1) | (14,1) (13,1) | Amber, Anna, Missile Toe, Snoozeleaf (1-3 foes each) |
| 2 | (19,3) (17,1) (14,3) | (16,2) (13,1) | not read |
| 3 | (17,2) (16,1) (16,0) | (14,4) (19,1) | not read |
| 4 | (15,3) (13,0) (17,0) | (22,5) (20,5) | **none** |

**How they move** (*seen*, load 1, four rounds of everyone on GUARD, then reloaded): the mounds came **about 5
squares in round 1** and then waited near whoever walked up; the snakes crawled 1-2 squares a round. So the mounds
reach us first unless we walk to the snakes. In try 9 the mounds reached our line in round 2 (*log*).

**The foes** (*record*; the screen AC is *seen*):

| | Giant snake (x3) | Shambling mound (x2) |
|---|---|---|
| Hit points | 20 | 49 |
| AC | 5 | **-4** on the panel (the record's own AC byte says 0; something adds -4; the panel is what the game uses) |
| THAC0 | 15 | 10 |
| Attacks | 1 bite, 1d3 | 2 arms, 2d8 each |
| Hit dice | 4 | 11 |
| Saves (poison, petrify, wand, breath, spell) | 13, 14, 15, 16, 16 | **7**, 8, 9, 8, 10 |
| Specials (the code, then Curse's meaning) | 67: **its bite paralyzes for 2d8 rounds** unless the target saves vs paralysis | 57: **swallows** (both arms hit: the victim can't move, then 2d8 twice a round, struck from behind, until the victim drops); 81: **weapon damage halved**; 82: fire and cold halved, or none on a save; 84: **lightning heals it 8**; 112: **immune to fire** |
| XP (the record's bytes; not checked) | 300 | 4,000 |

What we saw matches the codes: "SWALLOWING" on a mound's panel and 13-25 a round to Sir and Hal; Amber "HELD" by
a snake, then dead (49 to 0); the fighters missing about 3 swings in 4; one mound taking about 11 rounds of
fighters to bring to 19 HP (*log*, tries 7 and 9).

**What our spells do to them** (the spell lists from savage-frontier.md 2f; *rule* where marked):

- **Magic Missile**: always hits, full damage (it's a spell, not a weapon). The best thing we have against mounds.
  Try 9: four MMs and Sir killed mound D (*log*). Range about 11 for our level-5 mages (refused at 12, *log*).
- **Stinking Cloud**: range 3 (*log*, try 9: refused at 6, landed at 3). A foe in the cloud saves vs poison each
  turn or is helpless for 1d4+1 rounds (*rule*), and **a helpless foe is killed by one blow** (*rule*). A mound saves on 7+,
  so **each turn in the cloud is only a 30% chance**; snakes save on 13+, so a 60% chance. Jeremy's "Stinking Cloud first"
  is right in kind but slow on mounds: only about 2 in 3 will drop within three turns in the cloud.
- **Fireball**: nothing on mounds; good on snakes (5d6, they save vs spell on 16+).
- **Lightning Bolt**: heals mounds. Never.
- **Wand of Ice Storm** (it was in Sir's pack; a fighter can't use it, *log*): cold, so halved on mounds (*rule*);
  full on snakes.
- **Hold Person**: no effect on either (not persons).
- **Snake Charm** (cleric 2nd level, on Gateway's list): in Curse it charms every snake whose hit points fit in the
  caster's current HP, **with no saving throw** (*rule*). Amber (55 HP) would take two 20-HP snakes, Anna (49) the
  third. The giant snake's record has creature type 14, Curse's snake type. **Never memorized in any try.**
  Untested in Gateway: the first thing to check.
- **Melee**: Sir (THAC0 16, Long Sword +2) needs about 15 or more on the die against AC -4 with Bless and Prayer up,
  so 30%, and half damage (about 4). Hal (plain sword) about 25%. **Two fighters do about 3 damage a round
  between them to a 49-HP mound.** This is the number every plan missed.

## 2. Why we lost (nine tries, Players 264-266)

| Try | Plan | What happened |
|---|---|---|
| 1 | fighters QUICK | Sir walked into the mounds alone: dying |
| 2 | held line | a hand aim fired Snoozeleaf's Fireball onto our own line (the menu remembered FIREBALL) |
| 3 | held line | a hand cast lit FIREBALL, not MAGIC MISSILE (the same menu fault) |
| 4 | five QUICK | snakes dead, mounds at 44/46: AC -4 barely touched; Anna dying, boxed in by trees |
| 5 | fighters QUICK on the snakes | Hal 76 to dying in five turns |
| 6 | held line, Fireball and MMs on the snakes | the game dropped to its title screen mid-fight (a tool fault) |
| 7 | held line, Slow Poison swapped in | Krevish (an NPC) walked off and died; a mound swallowed Sir then Hal; a snake held Amber, then killed her |
| 8 | **Jeremy's plan** (Fireballs on snakes from range; fighters one mound at a time) | **all three snakes dead, nobody hurt**; then the fighters went in, Sir swallowed and dead, mound at 41 |
| 9 | Jeremy's plan, again | the mounds came first; MMs and Sir killed one; the second held Hal for about 11 a round; the clerics' 1d8 cures couldn't keep up; Hal dead, mound at 19 |

**What lost it, in order:**

1. **Melee on AC -4 with half damage.** Each plan's last phase was "the fighters kill one mound". That phase can't
   work: about 3 damage a round against 49 HP, while the mound can swallow someone. Tries 7, 8 and 9 all died there.
2. **The magic that works was spent on snakes.** In try 8 the Fireballs and MMs killed the snakes cleanly, and then
   nothing that ignores AC was left for the mounds.
3. **The fighters were on QUICK in the door save** (*seen*: Sir and Hal walked forward two rounds running with no
   menu; Space during the game's turn gave Sir his menu back). Tries 1 and 5 were QUICK on purpose; the tool turned
   it off in the others, but any try started by hand begins with the two fighters walking toward the mounds.
4. **Tool faults**, not tactics, lost tries 2, 3 and 6 (the remembered FIREBALL pick; the title-screen drop).
5. **Krevish** is an NPC: he walks to the foes on his own every try and dies. Count him out.
6. **Slow buffs.** In Gateway, Bless and Prayer take time to cast: try 9's Prayer, cast in round 1, only came into effect
   many turns later, after the mounds had arrived (*log*: cast 08:21, its aim opened 08:39, the tool's clock). They aren't up when the mounds arrive.

The fact Jeremy named (Stinking Cloud's range, ~3) was missing, and it's why try 9's cloud came late. But even in
range, a cloud stops a mound only 30% of the time each turn.

## 3. What the party had at the door (slot E, `gw265_star`)

| Member | Level (*record*) | HP | AC | In hand | Notes |
|---|---|---|---|---|---|
| Sir Cumference | paladin 5 | 59 | -2 | Long Sword +2, Shield +1, splint mail | **QUICK on**; carries the **Wand of Ice Storm** (can't use it) and plain bows |
| Hal Berd | fighter 6 | 76 | -2 | plain long sword, plain shield, plate | QUICK on; carries the **meteorite ore** (the Sword of Stonecutting +3 never made) |
| Amber Lance | cleric 6 | 55 | -1 | plain mace, shield, splint | Bless, CLW x4, Slow Poison x2, Hold Person x3, Dispel Magic, Prayer |
| Anna Thema | cleric 6 | 49 | -1 | plain mace, shield, splint | Bless, CLW x4, Slow Poison x2, Hold Person x2, Silence, Dispel, Prayer |
| Missile Toe | magic-user 5 | 28 | 6 | staff | MM x4, Mirror Image, Stinking Cloud, Fireball; carries the **+1 Armor of the Glacier** (he can't wear it); an unread MU scroll (2 spells) |
| Snoozeleaf | magic-user 5 | 28 | 4 | staff, Ring of Protection +2 | the same spells; an unread MU scroll (2 spells) |
| Krevish | fighter 5 (NPC) | 39 | 5 | short sword, chain | not ours to steer |

**Totals that matter against the mounds:** 8 Magic Missiles (3 missiles each at level 5, about 10 a cast, so about
80) and 2 Stinking Clouds. The two mounds have 98 HP between them. **Even with every MM on the mounds, it's short.**

Resting: the overland around (38-40,19-21) never let a rest finish (ettins, snakes; *log*); Loudwater's inn did. The
fight can be left (LEAVE ALONE) and come back to: [4C41] stays 0 until it's won.

## 4. What was missing

| Missing | Where it was | Effect on this fight |
|---|---|---|
| **Snake Charm** memorized (two clerics' 2nd-level slots, in place of Hold Person, useless here) | the clerics' own list | the three snakes out of the fight (or on our side) at no cost to the mages; untested in Gateway |
| **Fighters off QUICK** | Space during the game's turn | no fighter walks into the mounds |
| **Training**: 8 levels waiting (Sir, Hal, Amber, Anna, Krevish +1; both mages +2, *log*, Player 263) | Sundabar's hall: Everlund (22 steps on foot), the boat (Player 267 took this route *after* the fight) | the mages at level 6: a second 3rd-level spell each (Haste or a second Fireball); better THAC0 and HP for all. Gateway trains one level a visit |
| **Sir in the Armor of the Glacier** (AC -2 to -4) | Missile Toe's pack | a mound needs 14 not 12: swallows Sir about 12% of a round, not 20% |
| **The Wand of Ice Storm on a mage** | Sir's pack | about 8 a charge on a mound (halved), 3d10 on the snakes |
| **The skipped gear** (restored by edit after the fight): Mace +1 x2, Chain Mail +1 x2, Sword of Icewind Dale +1 and Shield +1 for Hal, Bracers AC 6 for Missile Toe, the Sword of Stonecutting +3 for Sir (Neverwinter's craftsman, from the ore Hal carried) | Nesme, Luskan, Gundarlun, the Hosttower, Neverwinter | Sir's +3 sword hits AC -4 about 10% more often; small, but every point counts at 3 a round |
| **The two MU scrolls' spells** (unread) | the mages' packs | unknown: worth a Read Magic before the fight |
| **Knowing the mound** (AC -4, weapons halved, swallow) | the records | the plan would never have relied on the fighters |

## 5. The plan

**The idea: the mounds die to magic and to helpless kills, never to a straight fight; the snakes are charmed or
burned; nobody walks into a mound's reach without a reason.**

**Before the fight** (the inn at Loudwater, then walk to (38,19), as Players 264-265 did):
- Sir wears the Armor of the Glacier; the Wand of Ice Storm goes to Missile Toe (camp TRADE). If Jeremy allows it,
  train first at Sundabar (see the choice below).
- Clerics: **Snake Charm x2 each** in place of Hold Person, Slow Poison and Silence; keep Bless, Prayer, CLW x4
  each, Dispel Magic. Mages: MM x4, Mirror Image, Stinking Cloud, Fireball each (as before).
- Both fighters **off QUICK**: Space during the first enemy turn, and check each fighter gets a menu.
- **Check 0, before anything else** (lab only, then reload): in round 1, Amber casts Snake Charm. If the snakes
  show as charmed, the plan stands; if not, the snakes get the Fireballs as in Jeremy's plan, and the clerics
  hold Spiritual Hammer instead.

**Round by round:**
1. **Round 1:** Amber casts **Snake Charm**, Anna casts it next turn (or the snakes left over get Fireball once a
   mage sees them, none of ours within 2). Everyone else **holds the line**, GUARD; nobody walks. The mages DELAY until
   a mound is in Magic Missile range.
2. **The mounds come first** (about 5 squares in round 1). **Every Magic Missile goes to one mound**, the nearest,
   until it's dead (about 5 casts), then the other. Missile Toe uses the **Ice Storm wand** on a mound when the MMs
   are gone (none of ours in the square around it).
3. **Stinking Cloud** only when a mound is within 3 of a mage **and** none of ours is in the cloud's 2x2. A mound
   that falls helpless is killed by **one blow from anyone** next to it: that's the fighters' job, and their only
   job against mounds.
4. **Fighters guard in front of the casters.** They strike a mound only if it's helpless, or if it's down to its last few
   HP. Mirror Image on both mages when a mound gets within 6.
5. **If a mound swallows someone:** every MM on that mound at once (the victim takes about 18 a round, so a 59-HP
   fighter has three rounds). The clerics cure the victim only if a CLW keeps him up for another round.
6. **Krevish:** ignore him; no area spell within 3 of him.
7. **Retreat line:** if both mages are out of MMs and a mound has more than 25 HP, the party walks away from it
   (mounds stopped chasing in round 2 of my look) and comes back after a rest. A lab rule, to be checked.

**What we expect by round 2:** snakes charmed or one Fireball on them; one mound at 5 squares or less; the first
two MMs on it. By round 4 or 5 the first mound is dead, and the second has had the second Stinking Cloud.

**The numbers:** about 80 from 8 MMs, plus about 24 from three wand charges, against 98 HP of mounds.
**It's close.** Each mound helpless in a cloud saves about 30 of that. With training (level-6 mages, two
3rd-level slots each), Haste on the fighters doesn't help much against the halving; **a second Fireball doesn't
touch mounds**; the gain from training is more HP for everyone and better saves, not more damage. So the plan
doesn't depend on training.

## 6. What the method would have caught

- **Step 1 (every enemy's stats from the records)** would have shown the AC -4, the swallow, and the half damage
  on the first day. Players 264-265 read the AC from the panel in the fight, by memory, after five losses, and
  never read the special codes.
- **Step 3 (resources)** would have counted the damage: 8 MMs against 98 HP. It would have shown that melee adds about 3 a
  round, that the magic is the whole fight, and that it was spent on snakes.
- **Step 4 (missing)** would have found Snake Charm in the cleric list (made for exactly this fight), the
  wand in the wrong hands, the armor in a mage's pack, and the QUICK flags.
- **Looking at the field** (enter, look, reload) would have shown that the trees move every load and that the mounds come
  first, before plans were made around "the snakes come first".

## The choice for Jeremy, and my recommendation

**Recommendation: fight it, with this plan, in the lab** (from the door save, as Rematch 9 did with L42). Not to undo
the edit: the Player is long past it. It's to learn whether the method finds a winning plan where nine tries failed. One
lab check comes first (does Snake Charm work in Gateway?), then up to two tries on the plan (card 17). A win confirms
the edit (the flag [4C41] = 1, nothing else) and tells us what the skip cost: about 8,900 XP by the records' bytes.

The options:
1. **Fight it in the lab, no training** (recommended): Snake Charm checked first, then the plan above.
2. **Train first at Sundabar, then fight**: more HP and better saves; costs a long walk and boat trip, and Gateway
   trains one level a visit. Only if option 1 loses twice.
3. **Don't fight it**: keep the report as the lesson. The fight's only reward is XP, which the Player's game doesn't
   need now.
