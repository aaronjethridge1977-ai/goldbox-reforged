# The Savage Frontier: Gateway and Treasures (party planning)

Gold Box Guide 17, 2026-12-15, for Jeremy (his ask, 16:59-17:30): design the party from the finales backwards; collect
the known fights; a plan for each member in every set fight that can stop the party. Numbers are read from the games'
own files (ECL, MON) and the books in `.lab/books` (read, paraphrased; no text copied). Tags as in the playbook:
*code* (the game's data), *book*, *players* (others' play), **estimate**, **open**.

## 1. What the games allow

**Classes** (both games): cleric, fighter, paladin, ranger, magic-user, thief. Paladins are human only; humans don't
multi-class but can dual-class. Elves multi-class among fighter, magic-user and thief; half-elves have cleric/fighter,
cleric/ranger, cleric/magic-user, fighter/magic-user, fighter/thief, magic-user/thief and two triple combinations;
dwarves, gnomes and halflings get fighter/thief. *book* + *players*

**Highest levels.** "Max" is the game's top level for the class.

| Class (prime) | Dwarf | Elf | Gnome | Half-elf | Halfling | Human |
|---|---|---|---|---|---|---|
| **Gateway** | | | | | | |
| Cleric | no | no | no | 5 | no | 6 |
| Fighter (Str 16- / 17 / 18+) | 7 / 8 / 8 | 5 / 6 / 7 | 5 / 5 / 6 | 6 / 7 / 8 | 4 / 5 / no | 8 |
| Paladin | no | no | no | no | no | 8 |
| Ranger (Str 18+) | no | no | no | 7 | no | 7 |
| Magic-user (any Int) | no | 6 | no | 6 | no | 6 |
| Thief | 8 | 8 | 8 | 8 | 8 | 8 |
| **Treasures** | | | | | | |
| Cleric | no | no | no | 5 | no | 10 |
| Fighter (Str 16- / 17 / 18+) | 7 / 8 / 9 | 5 / 6 / 7 | 5 / 5 / 6 | 6 / 7 / 8 | 4 / 5 / 6 | 12 |
| Paladin | no | no | no | no | no | 11 |
| Ranger (Str 16- / 17 / 18+) | no | no | no | 6 / 7 / 8 | no | 11 |
| Magic-user (Int 16- / 17 / 18) | no | 9 / 10 / 11 | no | 6 / 7 / 8 | no | 11 |
| Thief | 12 | 12 | 12 | 12 | 12 | 12 |

*book* (Gateway Journal, the level-limit table among its closing tables, OCR; Treasures Adventurer's Journal pp.337 and 342-343, read from the page). The
Gateway half-elf ranger cells at Str 16-/17 and the halfling fighter at 18+ were unclear in the scan: **open**.

**XP to reach the top level:**

| | Cleric | Fighter | Paladin | Ranger | Magic-user | Thief |
|---|---|---|---|---|---|---|
| Gateway | 6: 27,501 | 8: 125,001 | 8: 175,001 | 7: 90,001 | 6: 40,001 | 8: 70,001 |
| Treasures | 10: 450,001 | 12: 1,000,001 | 11: 1,050,001 | 11: 650,001 | 11: 375,001 | 12: 440,001 |

**A multi-class character's XP stays divided after one class reaches its top** (Treasures' Journal): the capped
class's share is lost. *book*

**Spells stop at 5th level in Treasures** for both clerics and magic-users. Magic-user 5th: Cloudkill, Cone of Cold,
Feeblemind, Fire Touch, Hold Monster, Iron Skin; 4th: Charm Monster, Confusion, Dimension Door, Fear, Fire Shield,
Fumble, Ice Storm, Minor Globe, Remove Curse, Bestow Curse; 3rd includes Fireball, Haste, Hold Person, Lightning Bolt,
Slow, Dispel Magic. Cleric 5th: Cure Critical, Dispel Evil, Flame Strike, Raise Dead, Slay Living; 3rd includes Prayer.
**No Delayed Blast Fireball, no Blade Barrier.** Rangers get some druid and magic-user spells at high level. In
Gateway, magic-users and clerics stop at level 6, so 3rd-level spells at most. *book*

**The working party** (*Jeremy*, 2026-12-15 17:37, his gut; **not decided** until the budget is firm and the checks
below are done): **paladin, fighter, two clerics, two magic-users, all human; the magic-users' race open** (human or
elf with Int 18: the same top level; the elf's traits in this engine and whether an elf can be raised still to check).
To test it against: (a) the firm XP budget; (b) whether either game needs a thief (every PICK, trap and thief-only
path in the scripts, as was done for Pools); (c) the NPCs who can join and the share of XP they take; (d) the hardest
set fights' foe sheets and the late spell lists.

## 2. The fights (catalogue cleaned, Guide 18)

Read from the scripts (ECL, MON, GEO) by the lab's `sfscan.py` (`.lab/guide18/savage/`, README there), which replaces
Guide 17's first pass. For every COMBAT: the monsters on **each path** that reaches it (branches are no longer merged:
where two paths load different foes they are alternatives), and **what decides whether the path gets there**. The
area cells show the kind: in Gateway, 4C20-4CEF each belong to one script (story cells, kept all game), while 4C00-4C1F
and 7Exx-7Fxx are shared by every area (reset or reused when the area changes); Treasures is laid out the same way
(00C9-02DF one script each; 00C0-00C8 shared). *code*

- **Once:** a story cell decides it. **Per visit:** only shared cells: the fight comes back when the area is entered
  again (Gateway's Kraken complex, Purple Rocks, Luskan's warehouses, the arena); counted once below. **Random:** a
  RANDOM roll decides (wanderers on squares, the arena's barracks bands). **Rest band.** **Unguarded:** no deciding
  cell found.
- **Dropped:** Gateway's 5.98 and 5.99 (a developers' test menu: a jump to any area, a test fight, an experience gift); 4 COMBATs.
- **Alternatives** are grouped (same script, same story cells, same events) and the largest counted. By hand: the
  finale's turning-back fight (Gateway 6.27, 84,100) is the other branch of the last fight, not an extra; the arena's
  big griffon fight counts the 8 griffons only (the ogres and hell hound fight for the party if freed: Cluebook Q).
- **Areas** are named by the Cluebooks' map letters: Gateway's GEO numbers 1-20 run in the Cluebook's order A-T except
  2 = E (the Kraken complex under Yartar); 27 is Ascore's final complex, 21 the wilderness. Treasures has one map a
  block (GEO1 = ECL1), named from each block's text: A Llorkh 16, B Geildarr's Keep 17, C Loudwater 18, D Secomber 19,
  E Leilon 20, F Waterdeep 21 and its caverns 22, H Daggerford 39, I Way Inn 40, J Yartar 23, K Triboar 24, L
  Longsaddle 25, M Tower of Twilight 49, N Mintarn 26, O Orlumbor 27, P the Farr Windward voyage 47, Q Neverwinter 28,
  R Port Llast 29, T Luskan 31, U Ruathym 32, V Mirabar 30, W Fireshear 33, X Firemines 34, Y Ice Peak 35-38
  (Aurilssbaarg, Bjorn's Hold, Icewolf, Freezefire's Lair), Z the Wandering Dwarves 50, wilderness 51. (G Smuggler's
  Dock and S the sea tours sit inside other blocks.)

| | Gateway | Treasures |
|---|---|---|
| COMBATs (debug dropped) | 282: once 193, per visit 69, random 17, rest 1, unguarded 2; 46 hold no monsters (a pile, a shop) | 271: once 254, unguarded 14, random/rest 3; 49 hold no monsters |
| Fights after alternatives are grouped | 201 groups | 161 groups (the lower bound) to every distinct foe set (the upper) |
| **Monster XP, every one-time fight once** | **~783,000** (869,485 grouped, less the finale's other branch and the arena's allies) | **~1.63-2.15 million** (the range is merged groups vs distinct foe sets; Treasures' events aren't decoded yet, so some groups of 4-12 rooms may be separate rooms) |
| Treasure | 26 piles, ~79,500 (the four trophies 64,000; Guide 17) | 100 piles, 324 items; the coin fields and whether this engine pays XP for treasure: **open** |
| Scripted XP (GIVE_EXP) | none (the debug block's only) | 5: three story rewards of **75** to the party (Orlumbor twice, the pirate ship's sinking), Harpell's training of one magic-user, the old man at the crossroads (15 a deed, three deeds) |

**Treasures' GIVE_EXP counts in thousands (estimate, one look):** Harpell's award is 5 x a table byte by the mage's level
(ECL1 block 49, 0x9A29: 1 1 1 3 4 4 6 9 23 25 75), which is exactly the experience between a magic-user's levels from 6
up (level 8: 45,000 to 9; 9: 115,000; 10: 125,000) if the unit is 1,000. Then the three rewards are **75,000 each to
every member** (Silver Blades' whole-party award gives each member the full sum), ~225,000 a member, plus the old man's
45,000. **Not yet seen in DOSBox: a second look before it goes to Jeremy** (request on the board). The Cluebook mentions
one more bonus (the Smuggler's Dock exit, after the Zhentil captain) that the five don't include: blocks with decode
errors may hold more.

**Monster XP by area** (once and per visit, first visit; the hardest fight in each in the lab's `*_groups.json`):

| Gateway | XP | Treasures | XP |
|---|---|---|---|
| A Yartar | 1,900 | A Llorkh | 57,100 |
| B Nesme | 2,500 | B Geildarr's Keep | 21,000 |
| C Silverymoon | 3,400 | C Loudwater | 14,900 |
| D Everlund | 8,100 | D Secomber | 25,400 |
| E Kraken complex | 11,000 | E Leilon | 31,400 |
| F Neverwinter | 6,800 | F Waterdeep, caverns | 51,000, 31,800 |
| G Port Llast | 10,100 | H Daggerford | 20,500 |
| H Luskan | 18,700 | I Way Inn | 35,900 |
| I Hosttower | 49,200 | J Yartar | 22,100 |
| J Tuern | 13,300 | K Triboar | 48,300 |
| K Gundarlun | 3,400 | L Longsaddle | 23,800 |
| L Purple Rocks | 12,900 | M Tower of Twilight | 52,100 |
| M Kraken HQ | 21,300 | N Mintarn | 166,700 |
| N Secomber | 300 | O Orlumbor | 82,000 |
| O Loudwater | 17,900 | P Farr Windward voyage | 83,900 |
| P Llorkh | 43,800 | Q Neverwinter | 60,500 |
| Q Arena beneath Llorkh | 116,600 | R Port Llast | 148,700 |
| R Star Mounts | 141,500 | T Luskan (less the gate's BASH, below) | 59,300 |
| S Sundabar | 40,200 | U Ruathym | 121,900 |
| T Ascore | 24,300 | V Mirabar | 106,800 |
| T Ascore's final complex | 214,600 | W Fireshear | 23,800 |
| wilderness, opening | 21,300 | X Firemines | 39,000 |
| | | Y Ice Peak: Aurilssbaarg, Bjorn's Hold, Icewolf, Freezefire | 39,200, 59,300, 137,800, 70,500 |

**Notes on the big ones:**
- **Gateway's finale** (6.27): Vaalgamon with 4 Zhentil commanders, 4 Kraken mages and 8 shambling mounds (~157,000),
  after mounds and ettins (32,000), trolls and ettins (11,800) and a mage with commanders (13,100). Its turning-back
  branch is 2 mages fewer. The Cluebook says a fast character can win it by running through.
- **The arena** (Q): ogres, hell hounds, then griffons with no rest (26,300 together); the cell block's griffons with
  the freed monsters' help (44,800 for the 8 griffons); the commander's room (21,300).
- **Treasures' Luskan gate:** BASH at the Hosttower gate starts the largest fight in either game (4 x 2 guards and 2
  Hosttower mages, then 8 stone golems, 10 guards, 8 mages: 85,400 counted once through the loop, more in fact). It is
  an option at the gate menu, not the way in: **left out of the budget**, and flagged for Jeremy as a fight the party
  should refuse (C17).
- **Treasures' groups of 4-12 fights on one story cell** (Freezefire's Lair 12, Aurilssbaarg 9, Way Inn 8, Longsaddle
  12) are counted as one fight in the low figure and as separate ones in the high; the room-by-room reading (by event
  square) is the open part of this step.

**Per member** (six PCs plus the NPCs, who take a share; Krevish can stay all Gateway):

| | 6 shares | 7 | 8 |
|---|---|---|---|
| Gateway, monsters + piles (~862,000) | 144,000 | 123,000 | 108,000 |
| Treasures, monsters only (1.63-2.15 M) | 272-358,000 | 233-307,000 | 204-269,000 |
| Treasures' GIVE_EXP, if in thousands (not divided) | +270,000 | +270,000 | +270,000 |

**What it changes from Guide 17's estimate:** Gateway is about a quarter lower once branches are separated and
alternatives grouped: with Krevish along (7 shares) **fighter 8 (125,001) is at the line and paladin 8 (175,001) out of
reach** on one-time fights; cleric 6, magic-user 6, thief 8, ranger 7 are reached easily. In Treasures **the caps turn
on the GIVE_EXP unit**: without it a single-class member ends near 320,000-400,000 (magic-user 10, 11 only at the top; cleric 9); with it
near 550,000-650,000 (magic-user 11, cleric 10, thief 12; ranger 11 at 650,001 at the line; fighter 12 and paladin 11
still out of reach without wandering fights). Training raises one level and cuts the XP to one point short of the level after (the books), so Gateway's
surplus over its caps mostly doesn't carry. **All estimates** until the DOSBox look and the
room-by-room Treasures reading.

## 2a. The party (Jeremy, 2026-12-16 07:27-07:37; for the Player)

**Decided by Jeremy:** paladin, fighter, two clerics, two magic-users; a **male human paladin leads** (so Treasures'
companion is Siulajia); the **magic-users are elves**; the **clerics are women**; **Krevish comes along** ("take him
and see how it goes"). Names are the guide's.

| # | Name | Race, sex | Class | Alignment | Notes |
|---|---|---|---|---|---|
| 1 | SIR CUMFERENCE | human male | paladin | lawful good | leads; front rank; the first down Geildarr's Keep's stairs in Treasures |
| 2 | HAL BERD | human male | fighter | lawful good | front rank; bow for the back-row turns |
| 3 | AMBER LANCE | human female | cleric | lawful good | second rank; the healer |
| 4 | ANNA THEMA | human female | cleric | neutral good | second rank; turning, Hold Person, Silence |
| 5 | MISSILE TOE | elf male | magic-user | chaotic good | back rank |
| 6 | SNOOZELEAF | elf female | magic-user | chaotic good | back rank |
| NPC | Krevish | human, fighter 2 (*code*: MON2CHA 60) | | lawful neutral | back rank, bow, plenty of arrows; never in our own area spells |

- **Abilities:** every score at the race's top that MODIFY CHARACTER allows (Jeremy's rule), before the first step out
  of the inn. Humans 18 in all; **paladin and fighter Strength 18/00** (*seen*, Player 237: MODIFY steps the
  percentile to 18/00; a female elf's Strength tops at 16). Elves: Int 18 (the
  Treasures magic-user 11 needs it), Dex 19, Con 18, Str 18, Wis 18, Cha 18 or the elf's top. The paladin's Cha 17 and
  Wis 13 come with the maximum.
- **HP:** the full hit die for every level plus Constitution (paladin and fighter +4 a level at Con 18, the others +2).
  Levels are what the game gives for the 3,000 starting XP.
- **Spells:** the magic-users **don't choose at creation** (*seen*, Player 237): the book comes with Detect Magic,
  Enlarge, Magic Missile, Read Magic, Sleep. **Both memorize Sleep** (the Cluebook: the early game's most important spell,
  both casters), the second slot Magic Missile. Clerics: Cure Light Wounds x2, Bless, Protection from Evil at cleric 2; **Hold Person from cleric 3** (3,001 XP: the
  start's 3,000 plus the first fight; with Wis 18 a cleric 3 has three 2nd-level slots, so 3 Hold Persons each).
- **Marching order:** SIR CUMFERENCE, HAL BERD, AMBER LANCE, ANNA THEMA, MISSILE TOE, SNOOZELEAF, Krevish in the back
  rank. Keep the paladin first for all of Treasures' Geildarr's Keep.
- **First buys in Yartar (the armory, event 4):** in this order as the money lasts: the paladin's and fighter's best
  body armour and shields, long swords; long bows and arrows for the paladin, the fighter and Krevish (Krevish: **plenty**
  of arrows, he charges when he runs out); the clerics' armour, shields and maces, slings and bullets; the magic-users'
  darts (the Cluebook: archers need arrows and magic-users darts, the arena especially) and staves. Sell the bandits'
  gear after the first fight.
- **House rules:** the series ones (no PC deaths kept; Con lost to raising restored; gear save edits allowed; maxed
  abilities; train until the hall says not enough experience; every spell a set fight needs at its start; fail fast,
  up to 5 round-1 restarts; Haste only when necessary; Bracers never on front liners). **New here:** take Krevish and
  keep him unless he spoils set fights (then ask the Lead; dropped, he doesn't come back). Accept Erek, Jagaerda and
  Muthtur when offered; **refuse Brinshaar and Rishpal** (the Cluebook: both betray the party). In Treasures, keep
  Siulajia once she joins and give the pair the blessing if they announce it (an abandoned lover does badly all game).
- **The Lead's three open points don't change the choice:** what the import drops costs only gear; whether Gateway
  banks XP past its caps changes only how much Treasures' first training cuts; the Int and Wis for 4th-5th-level
  spells are maxed anyway.

## 2b. The first stretch: Yartar and Nesme (Cluebook A and B; numbers are the Cluebook's map events)

1. **Yartar, the Inn of the Glowing Gem (2), where the game starts:** create the six, MODIFY to the maxima, memorize,
   save. Buy at the armory (4). Explore the town: the boat rentals (13) open only after some of it is seen.
2. **The bandits and Krevish (the first fight):** a man beset by bandits; help him. **Both magic-users' Sleep on the
   bandits**, each placed to catch as many as possible and none of ours (3x3). Take their coins and gear. Accept
   Krevish; follow him to his Captain and **accept the job** (refusing means fighting Krakens to get out). Krevish
   offers again: accept; his house (21) takes him back if missed.
3. **Train at Yartar's hall (5)** whenever anyone (Krevish too) has the XP. The Waterbaron (8) and the guard post (6)
   give background. Rent a boat to Nesme (boats are safe: wanderers rarely attack on rivers; the deposit comes back).
4. **Nesme:** rest at the inn or any off-street place inside the walls. Up to five bands of barbarians in the streets;
   lizard men ambush at the stock pens (13) if searched. **Trolls** in the ruins outside the palisade (the guard
   stations, 14): 100 gold a troll at the town hall (2); trolls get up again unless finished: keep hitting the fallen
   ones and use fire where there is any. Train back in Yartar when levels are due, or at the next hall.
5. **The Banite temple (7, the pest-banisher's shop):** walk in SEARCH mode to find it. Pick the lock or bash the door,
   then the secret door in the north wall the same way (no thief: the fighter and paladin bash). Inside: lizard men and
   orcs at the entrance (18), orcs and Banite clerics (17), then the evil cleric. **A set fight: the estimate first**
   (`docs/core/principles.md` Part II): enemy clerics cast Hold Person: strike them every round (C10), Sleep on the
   orcs, Hold Person back on the clerics (ours reach cleric 3 at 3,001 XP: **train at Yartar's hall after the bandits**, so both clerics carry Hold Person into Nesme). Save at the door.
6. **Stop and report** when the Banite cleric is beaten (the clue to Silverymoon): levels, gold, XP each, Krevish's
   conduct, every set fight's tries. The guide checks the route on from Silverymoon before the Player goes on.

## 2d. Gateway's route after Nesme (Cluebook order: rising difficulty, Jeremy's rule; *book* and *code*)

XP a member is the one-time monster XP up to that area's start, shared by 7 (six and Krevish), plus the 3,000 start;
random bands, piles and the trophies add to it. **Gateway's XP comes late:** half of it is in the arena, the Star
Mounts and the finale, so the hard middle fights are met at modest levels. The set fights listed are the largest
one-time fights of each area (the lab's `gw_groups.json`); each gets its estimate at the door (2b's method).

| Area (Cluebook) | The job | XP a member at the start | Set fights that can stop the party | Before going in |
|---|---|---|---|---|
| C Silverymoon | the festival, the Banite's ally, Erek (accept him) | ~4,000 | 2 trolls (2,000) | fire or finish fallen trolls |
| D Everlund | free Amanitas from the hidden dungeon | ~4,500 | owlbears with Zhentil fighters (2,100 each, three of them) | Sleep won't hold owlbears: Magic Missile, the front pair |
| E Yartar's Kraken complex | the cell (2c: the grating), the captain, the squid tank | ~5,700 | 4 giant squid (5,400: ranged weapons can't reach the submerged) | melee and spells only in the tank |
| F Neverwinter | the gardens; the magic shop | ~7,200 | 3 Zhentil fighters and 3 manticores (4,300) | the manticores' tail spikes: spread the back rank |
| G Port Llast, the Gallant Prince | the haunted ship | ~8,200 | ghouls, skeletons, zombies and 2 Hosttower mages (6,000) | elves resist ghoul paralysis (Pool's engine; unconfirmed here), the humans don't: clerics TURN first |
| H Luskan | the pirates' sailors | ~9,600 | scrags (2,300 each) | scrags regenerate like trolls |
| I Hosttower's dungeon | the statuette of the East; **refuse Brinshaar** | ~12,300 | 7 owlbears and 3 Hosttower mages (12,400), again with 2 mages (9,900) | the mages first; Stinking Cloud on the owlbears if learnt |
| J Tuern, K Gundarlun, L Purple Rocks | the islands; Jagaerda (leaves at the mainland) | ~19,300 | 2 fire giants (8,200); Kraken guards with otyughs (4,100) | fire giants hit hard: Sleep can't touch them |
| M Kraken HQ | the island fortress | ~23,600 | 8 Kraken guards and 8 otyughs (11,000) | the Cluebook's alarm: raised, it brings more fights |
| N Secomber, O Loudwater | **refuse Rishpal** (Vaalgamon's spy) | ~26,600 | Zhentil fighters with a manticore (2,900) | |
| P Llorkh | the medusa in the old castle; **every member buys a mirror first** and READYs it against her | ~29,200 | 2 griffons and 3 Zhentil fighters (12,300, three rooms) | **no shop or inn in Llorkh until rested, memorized and saved**: business there drops the party into the arena |
| Q The arena beneath Llorkh | three fights with no rest (ogres, hell hounds, griffons), the cells (Muthtur joins; free the ogres first, then the hell hound: freed after the hound, the ogres attack), the griffon battle, the commander (Rishpal dies here) | ~35,400 | the three in a row (26,300); 8 griffons (44,800) | **plenty of arrows and darts**; Sleep the ogres; Fireball or Stinking Cloud for the other two |
| R The Star Mounts | Ceptienne's aerie, the statuette of the South | ~52,100 | 2 black dragons (22,800 and 17,700); Ceptienne, a hooded medusa and harpies (16,500) | mirrors READY again; acid breath: spread out |
| S Sundabar | the four trophies, the stone golem | ~72,300 | 3 griffons (16,800); the stone golem (9,000) | |
| T Ascore | the statuettes' doors; room 3 needs **Knock** (2c) | ~78,000 | Ascorean mummies and skeletons (4,800) | clerics TURN |
| T Ascore's final complex | Vaalgamon | ~81,500 | mounds and ettins (32,000), trolls and ettins (11,800), Vaalgamon with 4 commanders, 4 Kraken mages, 8 mounds (157,000) | the last fights: everything spent |

## 2e. The NPCs' shares and the firm budget for the chosen party (Guide 18)

**Who joins and for how long** (*book*: both Cluebooks' NPC notes):

| Game | NPC | With the party | Policy |
|---|---|---|---|
| Gateway | Krevish | Yartar to the end | taken (Jeremy) |
| | Erek | Silverymoon's wilds until Amanitas is free (Everlund) | accept |
| | Brinshaar | the Hosttower's dungeon; betrays the party | **refuse** |
| | Jagaerda | Gundarlun; leaves at the mainland | accept |
| | Rishpal | from Loudwater; Vaalgamon's spy | **refuse** |
| | Muthtur | the arena's cells to Loudwater | accept |
| Treasures | Siulajia | from Geildarr's Keep; the paladin's companion | keep all game |
| | Jagaerda, Ougo, the dwarves (Gauhok) | for their stretches | accept |
| | Redleg | offered at his cell or on the stage | **refuse the offer**: alone he reaches the docks and the pier battle never comes; he joins in the boat anyway (*code*, Player 329, ECL1 32). Corrected 2026-12-19 (Strategist 4): there is **no Flint NPC**; "Flint:" is the Treasures Cluebook's margin tip-giver, and the tip's "him" is Redleg (Cluebook p.25, Ruathym 16). |

So Gateway runs at 7 shares, 8 in the Erek, Jagaerda and Muthtur stretches (a small part of its XP). Treasures runs at
7 (six and Siulajia), 8 at times. **Siulajia's regard:** the Cluebook says a lead who hangs back in fights or is cruel
to the helpless may not win her, and a lover dropped or lost hurts the lead's fighting for the rest of the game: **the
paladin fights in the front rank.**

**Levels at the checkpoints** (one-time monster XP at 7 shares, 2d's figures; the class tables are the books'; random
bands and piles come on top):

| Point | XP a member | Paladin | Fighter | Clerics | Magic-users |
|---|---|---|---|---|---|
| Gateway, the arena's door | ~35,000 | 5 | 6 (at 35,001) | 6 (the cap) | 5 |
| Gateway, the Star Mounts | ~52,000 | 6 | 6 | 6 | 6 (the cap) |
| Gateway, Vaalgamon's door | ~81,500 | 6 | 7 | 6 | 6 |
| Gateway's end (the finale, the piles) | ~123,000 | 7 (8 at 175,001) | 7 (8 at 125,001: **just short**) | 6 | 6 |
| Treasures' first training | | 7, no cut | 7 or 8, no cut | 7, cut to 110,000 (~13,000 lost) | 7, cut to 90,000 (~33,000 lost) |
| Treasures' end, GIVE_EXP x1 | +233,000-307,000 | 9 (350,001) | 9 (250,001) | 9 (225,001) | 10 (11 only at the top of the range) |
| Treasures' end, GIVE_EXP x1,000 | +~270,000 more | 9, 10 only at the top (700,001) | 10 (500,001) | **10, the cap** | **11, the cap** |

**What the budget says about the party:** nothing to change. The casters hit Gateway's caps early (clerics by the arena,
magic-users by the Star Mounts) and lose a little at Treasures' first training; the paladin and fighter carry every
point. If the 75s are thousands, the casters reach Treasures' caps and the paladin and fighter stay one or two levels short; if not,
everyone ends a level or two below the caps. **One practical rule either way:** train as soon as any level is due, and
in Treasures train straight after each 75 award (a lump that covers two levels loses the excess at the hall).

## 2f. Gateway's spells: the lists, the picks, the hard fights (Guide 18)

**The lists** (*book*: the Journal's spell tables; Gateway stops at 3rd level). Cleric 1st: Bless, Curse, Cure and
Cause Light Wounds, Detect Magic, Protection from Evil and from Good, Resist Cold. 2nd: Find Traps, Hold Person, Resist
Fire, Slow Poison, Snake Charm, Spiritual Hammer. 3rd: Cure and Cause Blindness, Cure and Cause Disease, Dispel Magic,
Prayer, Remove and Bestow Curse. Magic-user 1st: Burning Hands, Charm Person, Detect Magic, Enlarge, Reduce, Friends,
Magic Missile, Protection from Evil and from Good, Read Magic, Shield, Shocking Grasp, Sleep. 2nd: Detect
Invisibility, Invisibility, Knock, Mirror Image, Ray of Enfeeblement, Stinking Cloud, Strength. 3rd: Blink, Dispel
Magic, Fireball, Haste, Hold Person, Lightning Bolt and more (the scan cuts the rest of the list).

**How a magic-user gains spells** (*book*, the Journal): **one spell of his choice at each training**, plus any
identified scroll he can cast, scribed into the book (the scroll is used up; Read Magic or a shop identifies it).
Memorizing takes 4 hours plus 15 minutes a spell level, 6 hours when a 3rd-level spell is among them. Clerics have
their whole list.

**Every scroll in Gateway** (*code*: the item lists ITEM2-6 and the monsters' MON*ITM, the spell numbers Pool's, which
Gateway keeps: Ascore's door casts 31 = Knock, and every scroll's price is 450 a spell level a spell, so the levels
fit. Prices in gold; a shop's stock doesn't run out):

| Scroll | Spells on it | Where | Price |
|---|---|---|---|
| Magic-user, 1st | Charm Person, Protection from Evil, Magic Missile | Neverwinter's magic shop (F) | 1,350 |
| Magic-user, 2nd | **Invisibility, Knock, Stinking Cloud** | Neverwinter's magic shop (F) | 2,700 |
| Magic-user, 3rd | **Dispel Magic, Haste, Lightning Bolt** | Neverwinter's magic shop (F) | 4,050 |
| Magic-user, mixed | Sleep, Magic Missile, **Stinking Cloud** | the Kraken complex under Yartar (E), searching the storage room of scrolls | free |
| Cleric, 1st | Bless, Curse, Protection from Evil | Silverymoon's magic shop (C) | 1,350 |
| Cleric, 2nd | Hold Person, Resist Fire, Snake Charm | Silverymoon's magic shop (C) | 2,700 |
| Cleric, 3rd | Cause Blindness, Prayer, Dispel Magic | Silverymoon's magic shop (C) | 4,050 |
| Cleric | Cure Light Wounds x2 | Ascore (T), the trapped chest | free |
| Cleric | Cure Disease x2 | Ascore (T) | free |

No monster carries a scroll. Random treasure can hold more. A magic-user scribes a spell only once he can cast its
level (2nd-level spells from magic-user 3, 3rd from 5); each spell scribed or cast leaves the scroll. Clerics already
have their whole list: their scrolls are extra casts (USE), worth buying only with spare gold.

**Standing rule (Jeremy, 2026-12-16 10:01): get each magic-user every spell in the game.** It may not be possible;
it is the ideal. So **every scroll spell goes into both books** (buy each shop scroll twice: a scroll spell is gone
once scribed), and **the hall picks go to spells no scroll sells**, the most useful first, the same for both.

**The magic-users' plan:**

| When | MISSILE TOE | SNOOZELEAF |
|---|---|---|
| Training to 3 (about Everlund) | **pick Stinking Cloud** (Jeremy, 10:02: it matters more than Knock; both carry it from the start of the middle game) | pick Mirror Image |
| The Kraken complex (E), the free scroll | | scribe Stinking Cloud (and nothing else: Sleep and Magic Missile are known) |
| Neverwinter (F): buy the 1st- and 2nd-level scrolls twice (8,100) | scribe Charm Person, Protection from Evil, Invisibility, Knock | scribe Charm Person, Protection from Evil, Invisibility, Knock |
| Training to 4 | pick Mirror Image | pick Ray of Enfeeblement |
| Training to 5 (about the Kraken HQ and Loudwater) | pick Fireball | pick Fireball |
| Neverwinter again: the 3rd-level scroll twice (8,100) | scribe Dispel Magic, Haste, Lightning Bolt | scribe Dispel Magic, Haste, Lightning Bolt |
| Training to 6 | pick Slow | pick Slow |

**If gold runs short:** once both are 5, the 3rd-level scroll first (Dispel Magic, Haste: it can't be scribed before),
then the 2nd-level one (Knock matters only for
Ascore's room 3 and Treasures' locked cavern doors: 18/00 breaks most doors, Jeremy 10:02), then the 1st-level one;
one copy before two. The 2nd-level scrolls' spare Stinking Clouds stay on them for a cast each. Missile Toe's Ray of
Enfeeblement waits for Treasures' picks.
Spells **known** are not spells **memorized**: the loadout for each fight still follows the fight (Haste only when
absolutely necessary; Lightning Bolt never near our own line or the finale's mounds).

**Still missing at Gateway's end** (no scroll, no pick left): Burning Hands, Reduce, Friends, Shield, Shocking Grasp,
Detect Invisibility, Strength, Blink, Hold Person, Invisibility 10', Protection from Evil 10', Protection from Normal
Missiles, and the rest of the 3rd level. **Treasures:** its hall picks (magic-user 7-11) and its magic shops
(Waterdeep, Orlumbor, Neverwinter, Mirabar: stock not read yet) take them on, then 4th and 5th level; its one scroll in
a pile (Freezefire's Lair) holds only spells above 5th.

**The hard fights and the spells for them** (working rules from Curse's card, `curse-spells.md`, until Gateway's own
behaviour is seen: Gateway's engine is a different studio's build of the Gold Box, so each rule is checked the first
time it matters):

| Fight | Foes | Spells |
|---|---|---|
| Owlbears (Everlund, the Hosttower) | big, too many hit dice for Sleep | Stinking Cloud on the pack; Bless; the mages first (C10) |
| Trolls and scrags (Silverymoon, Nesme, Luskan) | get up again | finish the fallen; Burning Hands and Fireball are fire |
| Giant squid (the Kraken tank) | submerged: no missiles | Magic Missile and melee |
| The Gallant Prince's undead | ghouls paralyse | clerics TURN first; Protection from Evil on the front pair |
| Fire giants (Tuern) | 11 dice, hard hitters | Hold Person can't take them (not human); Stinking Cloud, Ray of Enfeeblement, Magic Missile |
| The arena's three (no rest) | ogres, hell hounds, griffons | Sleep the ogres; Stinking Cloud and Fireball on the other two (the Cluebook); arrows and darts for the rest |
| The 8 griffons | flying, many | Fireball, Stinking Cloud; the freed ogres and hound in front |
| Black dragons (the Star Mounts) | acid breath, a line | spread out; Fireball, Magic Missile; Bless and Prayer |
| Ceptienne with a hooded medusa | gaze turns to stone; Ceptienne casts | mirrors READY; Magic Missile on Ceptienne before her turn; Hold Person can't take the medusa |
| Kraken mages and Zhentil commanders (the finale) | casters with a guard | hit every caster before its turn (Curse's card rule 8: one hit each, not one at a time); Hold Person on the commanders; Stinking Cloud |
| Shambling mounds (the finale, 8 at once) | AD&D's mounds shrug off fire and grow on lightning (check the record before relying on it) | **Stinking Cloud first** (*Jeremy*, 2026-12-17: it has worked on them before): a mound that fails its save is helpless and dies to one hit, so cloud it (none of ours inside), then the fighters strike. Its range is short (about 3 squares): AIM to check range first, move in if needed. A foe that saves still coughs, and its AC drops; a second cloud makes it save again (*Jeremy*). Then Magic Missiles, Ice Storm (the wand), melee with Bless and Prayer, one mound at a time. Hold Person can't take them; no Fireball (immune) and no Lightning Bolt. Record (*seen*, Player 265): HD 11, 49 HP, AC -4, THAC0 10, 2 x 2d8, **swallows** a member in reach (13-25 a round until it dies) |

## 2g. Gateway's magic items: where each is won (Guide 18, *book*: the Cluebook's magic-item list; for the gear check)

| Area | Item | How |
|---|---|---|
| B Nesme | Mace +1, Chain Mail +1 | the Banite cleric |
| E Kraken complex | **Long Sword +2** (the one stolen at the start), Dagger +1, the magic-user scroll | the Kraken commander; the storeroom; the library |
| F Neverwinter | Arrows +1 x20 | the Master of the Indoor Gardens |
| F Neverwinter (from J's ore) | **Sword of Stonecutting +3** (double damage on stone: Sundabar's golem) | meteorite ore found in Tuern, made by Neverwinter's craftsman |
| H Luskan | Sword of Icewind Dale +1 (double on fire creatures), Wand of Ice Storm (3), Arrows +1, Mace +1, Composite Bow +1 | taken from the pirates |
| I Hosttower | Bracers AC 6 | the Hosttower wizard, with the statuette of the East |
| J Tuern | **Armor of the Glacier** (fire damage halved) | the old knight Kestutis, saved from pirates |
| K Gundarlun | Shield +1 | Jagaerda returned to the castle |
| L Purple Rocks | Shield +1 | the scrags north of the Kraken HQ |
| Q Under Llorkh | Broad Sword +1, Chain Mail +1 | the Zhentil commanders |
| R Star Mounts | **Wand of Defoliation** (the shambling mounds' bane), Necklace of Missiles (3 Fireballs), Dagger +1 | after Ceptienne |
| T Ascore | Elven Long Sword (+2 v. undead), Bow +2 and Arrows +2, Dwarven Battle Axe +2, Broad Sword +1, Crossbow and Quarrels +1, Chain Mail +1, Bracers AC 4 | the mirror room's pit; the mummies' chest; the ettin; the commanders; room 3's mage |

**Shops with magic:** Silverymoon's (C) and Neverwinter's (F) sell arrows +1 in tens (120 a ten) besides the scrolls
(2f), and a few +1 weapons, potions and a wand (*code*, ITEM2 35, ITEM3 37).

## 2c. The thief check (Guide 18, both games' scripts and maps; *code*)

**No path in either game needs a thief.** Every lock, trap and climb the scripts hold, and the locked doors in
Gateway's maps:

| Where | What | Without a thief |
|---|---|---|
| Gateway, the engine's locked doors (map door kind 2) | 1-11 door sides an area (Tuern 11, Star Mounts 7) | BASH (the 18/00 fighter and paladin) or KNOCK |
| Gateway, map door kind 3 (Kraken complex 2 sides, Llorkh 2, the arena 1) | meaning not read (Pool's PICK only clears a flag at kind 3) | carry KNOCK to be safe |
| Gateway E, the Kraken cell's grating (2.2 0x8780) | the way out of the cell: one member climbs | a Dexterity roll, d20 under DEX (+4 with one record flag): an elf at DEX 19 fails 1 in 20; a fall costs 2 HP and can be tried again |
| Gateway I, the Hosttower's trap room (3.9) | a magical lock, then a search finds the trap door | anyone; no roll on class |
| Gateway Q, the arena's keys (5.17 0x8FDD) | grab the guard's keys | anyone; no roll (the Cluebook's "thief or highest Dex" is advice) |
| Gateway T, Ascore's room 3 (6.20 0x8511) | BASH and PICK do nothing: **only KNOCK opens it** (the mage, Bracers AC 4; the ettin's room is the other way to the mirror-maps doors) | **a magic-user with Knock** |
| Gateway T, the trapped chest (6.20 0x8663) | DISARM rolls d100 against a record skill; BASH sets the trap off | the trap's damage (party-wide, small); the chest opens either way |
| Treasures F, the caverns' doors (1.22 0x82D7) | stuck doors: BASH (3 in 10 a try, repeatable); locked ones: PICK (thief skill), KNOCK or DISPEL MAGIC | **KNOCK or DISPEL MAGIC** for the locked ones |
| Treasures F, the caverns' west door trap (1.22 0x8D57) | found only by a thief's roll | not found: walk into it |
| Treasures Y3, Icewolf's chest (1.37 0x8EFE) | DISARM always gasses the party (a scripted capture, then the dwarves' rescue); BASH opens it | BASH, or take the capture story |
| Treasures, other boxes and chests (1.38's box, the 1.37 reward chest) | open on choice, no roll | anyone |

**What it means for the party:** a magic-user learns **Knock** before Ascore (Gateway) and before Waterdeep's caverns
(Treasures; or Dispel Magic, which both clerics and magic-users will have by then). Stinking Cloud stays the first
2nd-level spell for both; Knock comes after it on one of them. How a Gateway magic-user gains spells (a pick at the
hall, as in Curse, or scrolls from the magic shops) the Player sees at the first training. Two traps go off on us
(small damage). Nothing else is lost.

## 3. Next

1. ~~Clean the rows~~ (Guide 18, above). Left: Treasures room by room (its event squares), its pile fields, the
   GIVE_EXP unit in DOSBox.
2. ~~The thief check~~ (2c: no thief needed; Knock before Ascore and Waterdeep's caverns). ~~Gateway's route~~ (2d).
3. ~~The NPCs and the firm budget~~ (2e).
4. ~~Gateway's spells~~ (2f). Treasures' late lists (4th and 5th level) against its hardest fights: before Treasures.
5. ~~Candidate parties~~ (Jeremy chose, 2a).
6. For the chosen party, the estimate (core principles Part II) with each member's role for every set fight that can
   stop us.

## Inbox

- *seen* (Player 285, 2026-12-17, the original's import, Gateway slot A after the ending -> Treasures): Treasures' import is LOAD SAVED GAME -> GATEWAY -> the slot. It keeps levels, XP, HP, ability scores, status (an unconscious member stays unconscious), platinum, gems and jewellery and every item of five members, but **drops gold** (Treasures keeps platinum, gems, jewellery only), **unreadies every item** (AC 6 for all until readied again) and **dropped 4 of the magic-user's 12 items** (the Wand of Defoliation, an Elven Long Sword, two cleric scrolls; not a count limit: the paladin kept all 15; the cause not known): spend gold and hand round must-keep items before leaving Gateway. NPCs (Krevish) don't come.
- *book* (Player 285, 2026-12-17, the Lead's Treasures plan (3): **Treasures' route, a draft from its Cluebook** for the Guide to fold into a 2d-style section; every claim from the Cluebook unless marked *inf*; XP not given by the Cluebook, so "?"). **The opening:** Amanitas brings the party from Yartar to Milzorr's dwarves in Llorkh (A15). Llorkh's gates and boat shop stay shut until Geildarr is dead: A then B. The Cluebook's order is "the most logical and easiest" but the key tasks "can be done in almost any order". Gates: the first nine Lucky Paper missions open Mirabar (V); its Council opens Fireshear (W), then the Ice Peak (Y); Neverwinter (Q) needs Daggerford (H) and the Way Inn (I) first; Luskan (T) needs every mission but Ruathym and Mirabar. Fixed by the plot: A -> B; D -> E -> F -> G (the false guards take the party to Waterdeep); T, U, T; V -> W -> Y. Free: C or D first (C first); J-P and Q in any order (Mintarn and Orlumbor reachable from G or Q); M, R, S, Z optional.

  | Area | The job | Set fights that can stop the party | Before going in |
  |---|---|---|---|
  | A Llorkh | free the town with the dwarves | efreet and driders (7); Lordsmen and efreet (8); ettins and fighters (4, 5); harpies (12); the Keep's courtyard (6), "very large" | clear the town first (draws guards off the courtyard); **the paladin leads down the stairs** (decides Siulajia) |
  | B Geildarr's Keep | Cortarra, then Geildarr | Cortarra with cockatrices; Geildarr in two parts (a skeleton, Krakens, Zhentil captains, Hosttower mages; then Geildarr and many guards) | Detect Magic/Evil or Dispel shows which twin is Cortarra; accept Siulajia; Jarbarkas helps in part 2 |
  | C Loudwater | the undead quarter, the greenhags | ghouls, wights, wraiths (10-12); greenhags | daylight; TURN; SEARCH on at room 5 |
  | D Secomber | Amanitas; the first crystal battle | sorceresses, Kraken masters, Zhentil captains, hill giants (1) | only the first foe to fall drops a crystal |
  | E Leilon | the ambassadors (a trap) | 2 bulettes; spiders (one breathes lightning); spectres and wights | rest and memorize before the tavern (9); camp, save, rest before Waterdeep |
  | F Waterdeep caverns | the Zhentil base | stone guardians (2); the spider queen (8); the Zhentil captain, guards, hell hounds (15) | Stone to Flesh kills guardians; Neutralize Poison; Knock or Dispel for doors 9, 10 |
  | G Smuggler's Dock | ships; Golozz | Golozz, an ancient red dragon (optional, can wait: *inf*) | spread out; Lightning Bolts bounce off walls |
  | H Daggerford, Z Hall of Ten Doors | the Duke's castle | crystal battle (13); fire giants, mages, manticores (10) | magic weapons for margoyles; after 13 run to a town exit to catch the escapers |
  | I Way Inn | free Redbeard | 11 (each foe carries a crystal); 13 (neo-otyughs, greater margoyles, sorceresses) | |
  | J Yartar, K Triboar | the Waterbaron | crystal battle (K11); harpies and Hosttower mages (K12) | tell Triboar's guards you are *not* from Yartar; Charm for harpies |
  | L Longsaddle | the ranches | ettins (8, 9); harpies (17) | the market fight only 6 AM-3 PM |
  | M Tower of Twilight (optional) | Harpell trains a magic-user (500 PP) | an iron golem; electric spiders | +3 weapons and Lightning Bolt for the golem (Fireball heals it); *talk* to the old woman |
  | Q Neverwinter | free the ambassadors | crystal battle (25); fire giants (15) | submit to the search; a second arrest is exile; not the Fat Man |
  | N Mintarn | Southclaw Fort, the warehouses | crystal battle with reinforcements (15); 2 efreet, neo-otyughs, hill giants (20) | accept Jagaerda; no Fireball on fire giants |
  | O Orlumbor | the Talos temple | crystal battle (2); bulettes and kamfults (3) | buy the tunnel map (G7) |
  | P Farr Windward | the brand, Haalbok | Orlumbor guards and greater margoyles (6, 11) | accept Ougo; the brand before the guard post (15) |
  | R Port Llast, S sea tour (optional) | the pirates | 2 iron golems (19) | the tour first; hit the black-robed spy (21) every round (Slay Living) |
  | T Luskan (1st) | Jagaerda; Siulajia | stone golems, guards, mages (20); margoyles, captains, Banites (21) | never BASH the Hosttower gate (7) |
  | U Ruathym | free Redleg | the pier battle, reinforced three times (7); spectres, wraiths, wights (11) | sneak in, don't bash; **refuse Redleg's offer** (he joins in the boat anyway; no Flint NPC) |
  | T Luskan (2nd) | free Jagaerda (15-16) | a strong guard force (16) | |
  | V Mirabar | the Council | Kraken masters and sorceresses, then Zhentil lords (14); 4 black-robed spies (29) | check the CROWN; buy Hold and Charm scrolls (8) |
  | X Firemines, W Fireshear | the grand yeti, the beholder | two-stage fights, no rest (yeti, ice hounds, the magic-resistant grand yeti; the beholder with yeti) | Fireball the yeti; +1 bows and arrows; Dispel; Hold/Charm |
  | Y Ice Peak 1-4 | Aurilssbaarg, Bjorn's Hold, Icewolf, Freezefire | black-robed forces (Bjorn 3, 4); white gorgimeras; a vampire; the finale | Stone to Flesh; Charm then Hold Monster; a new save letter each stage |

  **Must not miss:** the paladin leads at the Keep's stairs; accept Siulajia (B7); Cortarra's dagger +2 and wand of magic missiles (B7), Geildarr's ring of protection +2; the Crown of Amanitas (D4: the only check of missions left); the potion of spell enhancement (E5); the Sword of Stalking +4 (F8); Mintarn's bow +2, arrows +2/+3 (fort 20) and the Tyrant's Trident +3; the Boots of Speed (K12); the Squid Shield +2 (after Yartar's Kraken base); bracers AC 2 (I13); the ring of electrical immunity (attack the Kraken spy at once, R20); the Bloodaxe and the Redshield (U11); Mirabar's two-handed sword +3 (the mine, 25); the three Wandering Dwarves' dungeons before Mirabar (*inf*); at the Ice Peak tell the Northmen the truth, never Rolsk's office, destroy both black-robed bands; Icewolf's chest: bash the top, never pick the lock. **No return:** leaving Bjorn's Hold; "yes" to Bleak Sky (train and heal in Icewolf first). **The Lead's or the Guide's call:** the order inside J-Q (the draft's *inf*: Q before N, O, P, since pirates take Siulajia on leaving Mintarn or Orlumbor); at Mirabar one free NPC slot: Gauhok, or Kriiador first for Steelfist's golden battle axe +3 (never refuse Gauhok then take Kriiador); at Ruathym check in DOSBox who is offered at Redleg's cell (the pier battle comes "only if Redleg is in the party"). The Journal: the start's word (headings don't count), Journal 46 the Triboar door (K20), 4 Rabgar's quest, 1/65/82 maps, 11 Amanitas' note.
- *seen* (Player 285, 2026-12-17, Treasures' import, more): **spellbooks kept exactly, memorized spells cleared** (clerics had 13, magic-users 8 in Gateway's save: all 0 after): memorize and rest before the first fight. The original refused to READY HAL's +2 Battle Axe (readied in Gateway); his +1 Sword of Icewind Dale readied.
- *seen* (Player 286, 2026-12-17, Treasures' Llorkh, the tavern (17) and the wall opening (3)): Lordsmen with griffons fall to Missile Toe's Fireball at the group plus Snoozeleaf's Stinking Cloud and the clerics' Hold Person in round 1, then melee; none down at Gateway's end levels (6-7). A member left UNCONSCIOUS at full HP by Gateway's ending stays so through a rest and a Cure Light Wounds in Treasures (no temple until Geildarr dies).
- *seen* (Player 287, Llorkh 14): Bane's temple: the Banites' Hold Person in round 1 held two casters and the driders dropped Hal and Snoozeleaf by turn 8; won on a reload with both Fireballs at the group and both clerics' Hold Person on the Banites first. Llorkh's cleared squares are not safe rests (GUARDS ATTACK!: Zhentil fighters, a griffon); the Cluebook's safe rests are the inns and the dwarves' quarter.
- *seen* (Player 288, 2026-12-17, Treasures' Llorkh: the driders 21, the courtyard 6, the efreet 8 and 7): the courtyard (6) is the only way to the efreet rooms 8 and 7, so it comes before them; with two Fireballs in round 1, aim the slower caster's at the far end of the enemy (a delayed Fireball can come down on our own line when the enemy has closed); driders and efreeti drop a fighter at a quarter HP in one round: pull him back and cure at half; a dying member (status dying) can be BANDAGED from any member's menu, which saved Hal in the courtyard.
- *seen* (Coach 22, coach3 lab, 2026-12-17): Gateway won't ready a bow while a shield or another weapon is readied, and says nothing (the row stays NO): un-ready the shield and the weapon first, then the bow; back to melee, the reverse.
- *seen* (Player 289, 2026-12-17, Treasures' Geildarr's Keep): with the foes in contact two rows deep, a Fireball centred three squares off our line catches the whole knot (the black-caped man's seven); Cortarra charms a member and her cockatrices petrify whoever stands next to them (a magic-user lost in turn 3): plan her fight to kill Cortarra and the adjacent cockatrices first and keep the magic-users off the cockatrices' squares; Dispel Magic cast at the twins (CAST, lower-case c on the walk menu) unmasks her.
- *seen* (Player 290, 2026-12-17, Treasures, Geildarr part 1 at 15,4; README 'Player 290'): the two Hosttower mages' area spell lands in round 1 (~20-30 to each member it catches) and the two Kraken masters kill a member from full HP in one round (three times in five tries); falling back through the north gap (24-25,10) bunched five members in the small room beyond, and one mage's spell caught all five before any of ours: fall back only after the mages are held or dead, or spread out beyond the gap.
- *seen* (Coach 23, coach3 lab, 2026-12-17): Treasures won't ready ANNA THEMA's (cleric) SLING even with her mace and shield unreadied: 'r' leaves the row NO, no message (cause not read; no sling stones in her pack).
- *book* + *seen* (Coach 23, 2026-12-17, for Jeremy, the Lead's 07:14 note): **Gateway's magic gear, who has it.** Where and how: 2g (the Cluebook's Magic Items, PDF pages 30-31; ECL treasure blocks not read: the book's list matched every item found). Held: read from Player 284's ending save `gw284_ending_A` (item records' plus byte) and Player 290's `ts290_siulajia_C` (Treasures now). **Unnamed magic** (the plus byte says magic, the name doesn't): SIR's Composite Long Bow (+1), 20 Arrows (+1), Dagger (+1); HAL's Long Bow (+2) and 15 Arrows (+2) (the Cluebook's Bow +2 and Arrows +2 from Ascore's mummies), still unreadied in Treasures.

| Item (2g) | Party at Gateway's end | In Treasures now |
|---|---|---|
| Sword of Stonecutting +3 | SIR (readied) | SIR |
| Armor of the Glacier | SIR (worn) | SIR |
| Sword of Icewind Dale +1 | HAL (not readied: axe in hand) | HAL (readied) |
| Dwarven Battle Axe +2 | HAL (readied) | HAL (not readied) |
| Bow +2, Arrows +2 | HAL (unnamed, not readied) | HAL (unnamed) |
| Composite Bow +1 | SIR (unnamed) | SIR (unnamed) |
| Arrows +1 (2 sets) | SIR: 20 named, 20 unnamed | SIR |
| Shield +1 (2) | SIR, HAL | SIR, HAL |
| Chain Mail +1 (3 in the game) | AMBER, ANNA (2) | AMBER, ANNA |
| Mace +1 (2) | AMBER, ANNA | AMBER, ANNA |
| Dagger +1 (3 in the game) | SIR (unnamed), SNOOZELEAF: 2 of 3 | SIR (both now) |
| Broad Sword +1 (2) | KREVISH (1; stays in Gateway) | none |
| Elven Long Sword (+2 v. undead) | SNOOZELEAF (carried, a mage) | not in the party now (left in the import or sold: unread) |
| Bracers AC 6 / AC 4 | MISSILE TOE / SNOOZELEAF | the same |
| Wand of Ice Storm | MISSILE TOE | MISSILE TOE (charges unread) |
| Wand of Defoliation | SNOOZELEAF | not by name (a 'Wand' +1 on SNOOZELEAF) |
| Necklace of Missiles | SNOOZELEAF | SNOOZELEAF |
| MU scroll, clerical scrolls | MISSILE TOE, SNOOZELEAF | MU scrolls only |
| **Long Sword +2** (the stolen one, the Kraken commander) | **nobody** (SIR's and MUTHTUR's long swords are +0) | - |
| **Crossbow and Quarrels +1** (Ascore's commanders) | **nobody** | - |
| Statuettes, Ring of Reversal, Card of Counting | quest items, given up at the end | - |

- *seen* (Player 291, Treasures, Geildarr part 1 at Llorkh's keep, 15,4): the two Kraken masters fall to Hold Person: both clerics' Holds at both Krakens in round 1 held both (and a mage with the spare target); a held Kraken dies to a blow. Part 2 (Geildarr and 13 Lordsmen) follows at once with no rest: keep a Magic Missile for Geildarr (25 HP, AC 8) and a Stinking Cloud for the Lordsmen at the front.
- *seen* (Player 292, 2026-12-17, Treasures' Llorkh after Geildarr): a plain Helm gives no AC (a Helm +1 gives 1); a magic-user can't ready a helm; the Gentlemen's Armory (3,5) identifies for 20 platinum an item and buys Chain +1 at 1,750, Bracers AC 6 at 1,200, Long Sword +1 at 250; **coins weigh one unit each (allowance 350 for a magic-user, 750 a cleric, 3,000 at 18/00): 10,000 platinum slows the whole party to move 3, and the first vault is Yartar's**: sell only what the party can carry; resting in Llorkh's street (2,3) draws 'GUARDS ATTACK!' (5 Zhentil fighters and an ettin): rest at the inn (10) instead.
- *seen* (Player 293, 2026-12-17, Treasures' Llorkh and Loudwater): a member moves at full speed up to his allowance + 512 (kit.py's rule holds): a shop's POOL then TAKE to each one's limit carries ~9,300 platinum in seven; Llorkh's boat (2,15 -> 3,15, 5 pp) takes the party W on the river to 12,3, on foot from there, 'ENTER LOUDWATER?' at 7,3 W; Loudwater's undead quarter (in by 14,7 S) fell to two level-7 clerics' TURN in round 1 (ghouls, wights, wraiths; four fights, none hurt, no spell spent).
- *seen* (Player 294, 2026-12-17, Treasures' Loudwater): the reward (Cloak +2) comes on a walk through the cleared quarter (at 14,10), no room to visit; a Cloak +2 stacks with bracers and a ring of protection; no rest in the street (the Woodlands Inn at 1,3); three greenhags (40 HP, AC -2, two 1d2+12 claws) in contact at the start fall to both magic-users' Stinking Cloud on their 2x2, then Magic Missiles; the pirates' Banites (Hold Person x4, Flame Strike) die to round 1's Magic Missiles before their Holds land; level 8 for clerics and magic-users at Loudwater's hall (8,15, 200 platinum).
- *seen* (Player 295, 2026-12-17, Treasures' Secomber): Loudwater's boat shop is at 3,14 (5 platinum); on the river every boat square costs 5 hours (a blocked one too) and the run Loudwater -> Secomber is about 15 squares (W, S, W; ENTER SECOMBER at 11,7 of the second map); Secomber's ghouls and wraiths (room 2) all fall to one level-8 cleric's TURN; the crystal battle (room 1, 16 foes in two knots with the party between) falls to one Fireball per knot in round 1 (the sorceresses inside them) and Holds at the Kraken masters, but a surviving sorceress charms a fighter: keep a Dispel Magic; the Crown of Amanitas is a CROWN entry on the camp menu, not an item.
- *code* + *seen* (Player 296, 2026-12-17, Treasures' overland, ECL1 block 51 0x9CF3): the encounter chance per check by terrain is 0% on terrain 3 and 8, 2% on rivers, 8% on 2, 15% on 4 (forest), 40% on 5 and 7; rest overland only on a 0% square (five rests on terrain 4 near the Dessarin bridge were broken, and the third fight of a spell-less party cost a magic-user); Leilon (global 1,22) is reached from Secomber only over the Dessarin bridge (24,16): road N from Secomber, then W (`p296/ts296/ovt.py`).
- *code* + *seen* (Player 297, 2026-12-18, Treasures' Leilon, ECL1 block 20 0x805B): in Leilon every square rests unbroken except the homes (event byte 2) and (12,13); rest in the street between rooms. Room 2's 'Waterdeep guards' are persons (Hold), room 5's spectres and wights fall to two TURNs in round 1; in room 6 kill the electric spider first and keep the magic-users out of its line (a full-HP magic-user died there in one enemy round).
- *seen* (Player 298, 2026-12-18, Treasures' Leilon room 6): kill the ELECTRIC SPIDER first with both magic-users' Magic Missiles in round 1 (24 HP: 8 + 16 at 8th level), before its turn; the room was then won with no damage (the first try, clouds first, lost SNOOZELEAF in one enemy round)
- *seen* (Player 299, 2026-12-18, Treasures' overland Leilon -> Waterdeep): walk the overland by the encounter chance, not road-first (ovfoot.py OVCOST=safe: all terrain 8, 0%): the road-first route met two wanderers in two squares of terrain 7, the second (4 ogre mages' Lightning Bolts in round 1, 4 fire giant mages, 2 cloud giant shamans) killed the NPC fighter; the safe route met none. Fire giant mages shrug off Fireball (use Ice Storm, range 8, and MMs).
- *seen* + *book* (Player 300, 2026-12-18, Treasures' caverns, the spider queen (2,3)): a giant spider's bite killed SNOOZELEAF and SIULAJIA outright (0 HP, status 6); NEUTRALIZE POISON cast in camp right after the fight brought each back at 1 HP (the Cluebook's 'on all those who go down'): carry one per cleric into a spider fight, and don't reload for a poison death until it's tried
- *seen* (Player 300, 2026-12-18, Treasures' caverns, the Zhentil rooms): the hell hound and guard patrols didn't stop at the Cluebook's three (seven met, most during FIX): until the captain (12,0) is dead, rest back through the portal in the west (2,11), not in the Zhentil rooms
- *seen* (Player 301, 2026-12-18, Treasures, the Smuggler's Dock (G)): the Sword of Stalking +4 (the spider queen's) is two-handed: the original refuses READY, silently, while a shield is readied; the map makers' maps go into the lit member's pack (don't buy with the NPC lit: she can't trade them); G's land gate is (15,9) facing E.
- *seen* (Player 301, 2026-12-18, Treasures, Daggerford event 2 (12,13)): two Hosttower mages at 6-7 squares died to one Fireball and a Magic Missile before they cast; Hold Person @ZHENTIL then held lords killed in one blow each: won with 2 HP lost.
- *seen* (Player 302, 2026-12-18, Treasures, Daggerford (H)'s streets): the Zhentil patrols don't stop at the Cluebook's three (seven met, most during FIX or REST near (7,12)); they come as a knot NW of the party: a Fireball centred 4 squares off our nearest member, or Ice Storm (reaches 2 squares) 3 off, takes the whole knot; rest inside a room ((11,14), unbroken twice), not in the street.
- *seen* (Player 302, 2026-12-18, Treasures, Daggerford event 3 (11,14)): the sorceresses and mages start mixed in among the party; one sorceress's Lightning Bolt killed all three sorceresses (34 each) along with hitting three of ours: interrupt with blows and Magic Missiles, no area spell, Hold the mages.
- *seen* (Player 303, 2026-12-18, Treasures, Daggerford's HQ (13) at (6,9)): **the alliance's crystal colour is the faction you strike first** (we Fireballed the sorceresses first: a second green; ANNA: 'PERHAPS WE SHOULD ATTACK A DIFFERENT OPPONENT FIRST'): with a green in hand, open on the Kraken masters (blue) or the Zhentil lords (red); the Way Inn's 11 is the next chance. The HQ also sends a 3-foe second wave (lord, Kraken master, sorceress) from the south-east about round 3.
- *seen* (Player 304, 2026-12-18, Treasures, the Way Inn's barracks (3)): **a Hosttower sorceress's Lightning Bolt in a mixed-in start bounces off the room's walls: one bolt did 15 + 30 to one magic-user (41 HP: dying) and another 26 + 26 to a cleric**; in a tight room the sorceresses are round 1's first targets (MMs, holds, blows) before anything else.
- *seen* (Player 305, 2026-12-18, Treasures, the Way Inn (11)): **the crystal colour is the first foe to *fall*, not the first struck**: we Magic-Missiled a Kraken master first, but a held Hosttower mage fell first (SIR slew him) and the crystal was green again; for blue or red, hold the Hosttower casters (keep them alive) and kill a Kraken master or a Zhentil lord first. Also *seen* there and in 13: great margoyles take no Fireball damage; six sorceresses in sight of a corridor start get 5 bolts off in round 1 before our magic-users act.
- *seen* + *code* (Player 306, 2026-12-18, Treasures' overland and Yartar, ECL1 block 23): **Yartar is entered only from the north road (17,16), from Triboar's side (16,17) or by river; from the Daggerford side cross the Dessarin bridge (24,16) and come back west along the road** (from (17,18) south of it: 'THE WATER IS TOO DEEP!'). Yartar: training hall (3,9), the Vault (9,5) (deposit coins there: SIR's move 3 was coins), the inn (1,9). The walk met three wandering bands in ~16 squares (bulettes, 12 pirates, a wight/ghoul band: TURN in round 1 ended it).
- *seen* (Player 307, 2026-12-18, Treasures, Yartar's Kraken base (14,15)): **Hosttower sorceresses in a two-knot room get their Lightning Bolts off in round 1 before our magic-users even when both open with Magic Missile** (2 of 4 broken, the 3rd's bolt bounced 13+26 / 28+14); **cockatrices cross the room in round 1 and one touch for 1 HP turned a cleric to stone**: keep the soft members out of the cockatrices' reach or hold them (Hold Monsters) before they arrive. At camp, MEMORIZE's 'SPELLS OK? KEEP EXIT': K keeps, EXIT throws the picks away.
- *seen* (Player 308, 2026-12-18, Treasures, Triboar's hideout, ECL1 24): **a party with no dwarf or elf finds a secret door only by luck: stand on it with SEARCH on and LOOK repeatedly** (Triboar's (5,0) took ~50 LOOKs, 10 minutes each); harpies with two Hosttower mages in a knot fall to two Fireballs before they sing; the Waterbaron's room starts us between two knots with six Lightning Bolt casters (lost twice; the Lead has it).
- *seen* + *code* (Player 309, 2026-12-18, Treasures, Longsaddle, ECL1 25): **Longsaddle's ranch fights all wait for the market fight** (06:00-14:59 only; before it every ranch house 'welcomes' the party) and **the market's done flag is set before ATTACK/FLEE**, so fleeing it loses it; the inn (8,7) is the only place REST is allowed. The game runs at **VETERAN** (party file byte 38 = 3).
- *seen* (Player 310, 2026-12-18, Treasures, Longsaddle's ranches, ECL1 25): **Banites (C5, 4 Hold Persons each) and Kraken masters together: a held member dies to one KM blow ('WITH ONE CRUEL BLOW'), and three Banite holds in round 1 held five of us**; a cleric's **Silence 15' on the Banites' knot makes their casts 'SPELL ABORTED'** (cast it round 1, before they hold us); the ranch house's entry square sets the field ((13,11): a clean front; (14,10): mixed among the foes).
- *seen* (Player 311, Longsaddle's Legson's ranch, 2026-12-18): Silence 15' is a delayed cast: Banite Hold Persons begun before it still go off; against six Banites it came too late in 3 tries. In the barn (1,15), a Stinking Cloud on each cockatrice next to our line won it with none down; one cockatrice left unclouded stoned a cleric (no temple in Longsaddle).
- *book* (Strategist 1, 2026-12-18, the Cluebook's Luskan event 13): **a crystal battle's wrong colour isn't fatal**: if the party reaches Jagaerda in Luskan without one of each colour, she gives the ones still needed. In a crystal battle kill the casters first; try for the colour only when it costs nothing.
- *book* + *code* (Strategist 1, 2026-12-18, the Cluebook's Tower of Twilight (M) and section 2's GIVE_EXP reading): **Malchor Harpell trains one magic-user a game (500 platinum, after the maze's electric spiders and iron golem) for a level's experience**: the early road to a 10th-level pick (Minor Globe) for one MU.
- *seen* (Player 313, the Tower of Twilight's iron golem, 2026-12-18): **a golem in a walled pocket is fought with steel alone**: no Lightning Bolt where the wall one square past it bounces the bolt back through our line; members who can't hurt it (+3 needed) step out of its reach and guard; two fighters with +3/+4 swords took 120 HP in ~4 rounds (its 4d10 blows: a cleric 69 -> 23 in one round; she cured herself).
- *seen* (Player 320, Treasures' overland Way Inn -> Neverwinter, 2026-12-18): **ogre bands and drider nests die to round 1's instant attacks on their caster knot** (the Wand of Ice Storm at the knot's middle, ~16-20 to each figure, then a Fireball on the same aim), fighters holding the line; an ogre mage alive by round 2 walks up and Stinking-Clouds our packed start (two of ours helpless, a giant beat one down). **Driders start the fight under Fire Shield: never melee them** (SIR died striking one). **Electric spiders' shocks reach the back rank** (Fireball them first). Vampires drained twice despite TURN: Fireball them at range.
- *seen* (Player 320, 2026-12-18): **don't plan on resting on Treasures' overland**: rests on terrain 2-5 and even 3 broke almost every time; a whole rest held on the road (17,28) and at (11,12) (terrain 8). **In Neverwinter, ENCAMP in the street calls the guards (an arrest; the second arrest exiles the party to Farr Windward): rest only in an inn** (Inn of the Warm Water Way, (14,6) E, 1 platinum).
- *code* (Player 321, 2026-12-18, Treasures' Neverwinter, ECL1 block 28 0x896B/0xAEA7, `player_lab/p321/notes/ecl28.txt`): **every street step in Neverwinter rolls 1 in 49 for the guards until both ambassadors are free** (the second arrest exiles to Farr Windward): free them by the route with the fewest street squares (the cell from the gardens, then the Fat Man's tavern; LOOK AROUND, never TALK), camp and rest only on indoor squares (the stronghold, the tavern's (8,2)); garden squares always break a rest.
- *seen* (Player 322, Treasures' Mintarn warehouse 60, 2026-12-18): **no melee on a fire giant mage once it has cast Fire Shield** (SPELL:FIRE SHIELD on row 23): SIR struck it and was zapped from full to 0; Magic Missile or Hold it instead.
- *code* (Player 322, Treasures' Mintarn, ECL1 block 26, `player_lab/p322/notes/ecl26.txt`): **in Mintarn, rest only in the guardhouse (12,8), the inn (6,3), a cleared warehouse square or the castle**: the Fort's squares and the fight squares call wanderers on every rest until the Fort is cleared; outdoors the guards send you to the inn.
- *seen* (Player 322, Treasures' Mintarn HQ, 2026-12-18): **the HQ's last wave (3 sorceresses, 2 captains) arrives together across the room: two Fireballs on its middle end it** before it casts; hold the mages' last Fireballs for it.
- *seen* (Player 323, Treasures' Mintarn, 2026-12-18): **before leaving Mintarn, read the NPCs' item lists: TAKE puts loot on an NPC when the members are full**, and SIULAJIA (kidnapped at the dock) held the party's Tunnels of Orlumbor, firedock map, Luskan High Captains and treasure map; an NPC's sheet has no TRADE (moved by save edit, the Lead's 18:16). Keep a slot free on a member for quest items.
- *seen* (Player 323, Treasures' Orlumbor magic shop (4,5), 2026-12-18): **gems sell for 50-500+ platinum each (107 gems: about 14,600) and a coin weighs one unit**: a member moves at full speed up to its allowance + 512, so sell, buy (Wand of Ice Storm 4,000), take each member's share up to that and leave the rest.
- *seen* (Player 328, Treasures' Port Llast (9,13), 2026-12-19): **one TURN by a level-9 cleric removed all six spectres in round 1** ('THE PARTY HAS WON', 0 XP, no treasure, nobody hit): against spectres TURN first, before any blow or spell.
- *seen* (Player 328, Treasures' Port Llast (6,13), 2026-12-19): **'ELECTRIC SPIDER BREATHES LIGHTNING': 24 flat to each figure in its line, its own queen included, before our first turn**; ANNA's ring from the Kraken HQ (taken for electrical immunity) did not stop it. Kill the spiders first; a Stinking Cloud makes them helpless.
- *seen* (Player 328, Treasures' Port Llast (7,10) and Luskan (10,2), (11,1), 2026-12-19): **Ice Storm wand charges (instant, no save, d2<=5) in round 1 broke three fire giant mages, two Hosttower sorceresses and two Banites before any of them cast**; a 2x2 figure is hit when any of its squares is inside. Aim at an open square the holder can see (an aim behind a wall corner is refused).
- *seen* (Player 328, Treasures' Luskan street, 2026-12-19): **a lone Hosttower mage in a walled pocket cast Fireball, Ice Storm, Lightning Bolt, Hold Person and Magic Missiles while its 5 guards and captain held our front** (SIR 92 -> 3): in a patrol, Hold Monsters or Magic Missiles on the mage in round 1, not blows on the guards. Patrols met at (9,3)/(10,1) three times in four passes: walk round, and FLEE (it worked) when hurt.
- *seen* (Player 329, 2026-12-19, Treasures, Ruathym's mansion (4,3): 4 spectres, 4 wraiths, 4 wights in contact): **two cleric-9 TURNs in round 1 removed all twelve; nobody was hit** (won in 4 turns). Walking the mansion before it, a wanderer group (6 wights, 3 spectres) drained SIR twice before the TURNs landed: the door save is the cure, not the wanderers' fight.
- *seen* (Player 329, 2026-12-19, Ruathym (7,0), pirates and 5 witch doctors with the first strike): unbuffed the first strike cost 167 HP; **after doorstep PfE on all, Mirror Images, a Minor Globe, Bless and Prayer it cost about 50**. Against Hosttower mages and sorceresses (auditorium, room 125, two patrols) **an Ice Storm wand charge at the caster knot on the first wand turn (18 each, instant) killed or crippled them before most cast**; a mage's own Ice Storm (4th level) still hit through MISSILE TOE's Minor Globe.
- *code* (Player 329, ECL1 32): **Ruathym: refusing Redleg's join at the stage or cell skips the pier battle and he joins in the boat anyway; with Redleg in the party the mansion's undead wanderers never come.** The stage route (SNEAK IN, then ANNOUNCE YOURSELVES and win) frees him with one fight and no prison-block steps; the cell route costs the guardhouse and two captains plus ~30% patrols a step after the alarm. No Flint in Ruathym's script.
- *seen* (Player 330, 2026-12-19, Treasures, Mirabar's Council (7,10)): **12 sorceresses (20 HP) in three knots round the party: one Ice Storm wand charge on each far knot in round 1 (instant, ~13 each) plus blows and Hold Person on the ones touching us broke them before most cast**; wave 2's sorceresses arrive in a knot far east: one Fireball. Won with none down, 3 charges.
- *seen* (Player 330, 2026-12-19, Treasures, the overland Luskan-Mirabar): **a band of 5 Zhentil lords, 5 Kraken masters and 2 black-robed spies (Slay Living) is a set-fight-sized wanderer: the spies first** (a Slay Living killed SIULAJIA at 57 HP in round 3).
- *code* + *seen* (Player 344, 2026-12-19, Treasures, Icewolf, ECL1 37): **take the Northmen's gift (10,0: the Northhelm +2) before leaving by the archway**: stepping on (8,10) facing W sets [0238]=255 (Northmen hostile: the gift becomes a fight of 10+4); the chest (8,14) lies behind two set fights ((11,14) 2 masters + 2 mages, (9,15) one spy) and **BASH opens it with no trap** (DISARM gasses the party and adds 2 to [0239]); Bleak Sky's NOT TIME adds 1 to [0239], IT IS TIME only turns the party west; the trainer asks 200 pp a level (pool platinum by TRADE).
