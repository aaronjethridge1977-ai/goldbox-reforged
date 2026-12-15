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

## 3. Next

1. ~~Clean the rows~~ (Guide 18, above). Left: Treasures room by room (its event squares), its pile fields, the
   GIVE_EXP unit in DOSBox.
2. The thief check: every PICK, trap and thief-only path in both scripts.
3. The NPCs who join and their shares (whether to keep Krevish in Gateway is Jeremy's call: one share in seven).
4. The XP budget, firm: each class and race at each finale.
5. The late-game spell lists, game by game, against the hardest fights' foe sheets.
6. Two or three candidate parties, judged at both finales; Jeremy decides.
7. For the chosen party, the estimate (core principles Part II) with each member's role for every set fight that can
   stop us.
