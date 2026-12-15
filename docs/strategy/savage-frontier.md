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

## 2. The fights (first pass, from the scripts)

Read with `tools/ecl.py` (Gateway: Curse's command table, every block without an error; Treasures: Pools' table, a few
errors) by the Combat lane's Curse XP script, adapted (lab: `.lab/guide17/savage/`, `cxp.py` and `cxp_t.py`, with
the raw rows). A fight's XP is its monsters' award: Gateway's records as Curse's (award + per-HP x HP, plus coins and
items carried); Treasures' records carry the award at +0x198 (*code*: matches Gateway's award + per-HP x HP for the
griffon and the orc). Treasures' coins and carried items aren't counted yet.

| | Gateway | Treasures |
|---|---|---|
| Distinct scripted fights (variants of one fight counted once, at the largest) | 215 | 217 |
| Their monster XP, each fought once | ~984,000 | ~2,320,000 (**overstated**: some rows join several branches' monsters) |
| Scripted treasure piles | 26, ~79,500 (the four trophies alone 64,000) | not read yet |
| Fights from random tables | 1 | 12 |

**Gateway's tops are within reach:** at ~150,000 a member every class but the paladin (175,001 for 8) gets there
from scripted fights alone. **Estimate, per member, six in the party, nothing repeated:** Gateway ~150,000-165,000; Treasures adds ~300,000-390,000.
So by Treasures' end a single-class member holds very roughly **450,000-550,000**. **Enough for** magic-user 11
(375,001), cleric 10 (450,001, about at the line) and thief 12 (440,001); **probably not** for ranger 11 (650,001),
fighter 12 (1,000,001) or paladin 11 (1,050,001) without wandering fights. Wandering fights repeat, so the gap is
time, not impossibility. A multi-class elf fighter/magic-user would get half: magic-user about 9-10, not 11.
**All of this is an estimate** until the rows are cleaned (one-time against repeatable, alternatives, NPC shares,
Treasures' coins, items and piles).

**Gateway's hardest fights** (by XP; a first cut, not yet by danger): the finale (Vaalgamon, 4 Zhentil commanders, 4
Kraken mages, 8 shambling mounds: ~157,000; a smaller version if the party turns back: 2 mages); the arena (8 griffons,
2 ogres, a hell hound); two pairs of black dragons; Ceptienne with a hooded medusa and harpies; 7 owlbears with 3
Hosttower mages; 4 giant squid that missiles can't hit; 8 Kraken guards with 8 otyughs.

**Treasures' hardest fights** (same caution): the Luskan gate (stone golems, Hosttower mages, Luskan guards); cloud
giants with shamans; the Blackrobed masters, mages and spies (with a fire elemental); two large iron golems; fire
giants with fire giant mages; Northmen with witch doctors; great margoyles, neo-otyughs and Hosttower sorceresses
under a Zhentil lord; a beholder with yeti chiefs and ice hounds; eight ettins.

## 3. Next

1. Clean the rows: one-time or repeatable, alternatives, the debug blocks (Gateway 5.98-5.99), each script area named
   from the Cluebooks' maps; Treasures' piles, coins and items.
2. The XP budget, firm: each class and race at each finale.
3. The late-game spell lists, game by game, against the hardest fights' foe sheets.
4. Two or three candidate parties, judged at both finales; Jeremy decides.
5. For the chosen party, the estimate (core principles Part II) with each member's role for every set fight that can
   stop us.
