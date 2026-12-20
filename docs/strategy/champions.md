# Champions of Krynn: the party's creation and the route (Strategist)

Gold Box Strategist 4, 2026-12-19 18:29- (unattended). For the Player, who plays the original in DOSBox with Jeremy's
party (`docs/strategy/krynn-party.md`: final). In the form of `savage-frontier.md` 2b-2g. Sources, each line tagged:
*book* (the Champions Cluebook, Journal and Rule Book in `.lab/books/Champions of Krynn/`, page or map event given),
*code* (the game's decoded scripts in main's lab `~/gbr/lab/data/c267/krynn/dis/`, read only; `docs/champions-changes.md`),
**open** (the books don't say: the Player reads it on screen and records it). No riddle answers, passwords or
copy-protection words here: they stay in `.lab`. *seen* marks what a Player saw in DOSBox (README 'Player N').
Strategist 5 (2026-12-20 03:20-, unattended) folded the Players' notes 349-363 and Krynn's quirks (section 2a).

Numbers after a letter are the Cluebook's map events (A5 = Throtl, event 5). Set fights get their plans in
`champions-fight-plans.md`; the area names for the progress log are in `docs/progress/champions-areas.txt`.

## 1. Creating the party (the Player, before BEGIN ADVENTURING)

**The copy-protection word:** the original asks a word from a page of the Rule Book or Journal at the start **and
again at some SAVEs, before the slot list** (*seen*, Players 352, 360, 362: a save script's keys go into the box; check
the save file's time after). The Player answers from `.lab` (never copied anywhere). Ours skips it (Jeremy,
2026-12-19).

**The screens, in order** (*book*, Rule Book p.2): CREATE NEW CHARACTER → PICK RACE → PICK GENDER → PICK CLASS →
CHOOSE GOD (clerics only) → PICK ALIGNMENT → the rolled scores (keep any roll) → NAME (15 letters) → SELECT COMBAT
ICON. Then on the Party Creation menu **MODIFY CHARACTER** each one to the scores below and the most HP the screen
accepts (MODIFY works only before adventuring: do it for all six before BEGIN ADVENTURING). **There is no robe
screen in the books:** a good mage is a White Robe by alignment (*book*, Journal p.15). If the game shows a robe
choice anyway, pick **White**, and say so on the board (main's record map, `champions-changes.md` section 2, byte 0x5E).
*Seen* (Player 349): **no robe screen** (a neutral-good mage reads WHITE MAGE) and **no order screen** (the knight is
KNIGHT OF THE CROWN, LAWFUL GOOD only).

**The maxima** (Jeremy's series rule: every ability at the race's maximum; *book*, Journal p.56; the lab digest's
reading of the page image):

| # | Name | Race, gender | Class (god) | Alignment | STR | INT | WIS | DEX | CON | CHA | Starts at |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SIR LOIN | human male | Solamnic knight (Crown) | lawful good | 18/00 | 18 | 18 | 18 | 18 | 18 | level 1 |
| 2 | AXEL GREASE | human male | fighter | lawful good | 18/00 | 18 | 18 | 18 | 18 | 18 | level 2 |
| 3 | BAND AIDA | Qualinesti elf female | cleric (Mishakal) | lawful good | 16 | 18 | 18 | 19 | 18 | 18 | level 1 |
| 4 | BOO BEGONE | Qualinesti elf female | cleric (Majere) | lawful good | 16 | 18 | 18 | 19 | 18 | 18 | level 1 |
| 5 | MOONSHINE | Qualinesti elf male | mage (White Robe) | neutral good | 18 | 18 | 18 | 19 | 18 | 18 | level 2 |
| 6 | LUNA TICK | Qualinesti elf female | mage (White Robe) | neutral good | 16 | 18 | 18 | 19 | 18 | 18 | level 2 |

- **Elves: Qualinesti for all four** (the books give Silvanesti and Qualinesti "identical abilities and bonuses";
  the Silvanesti's higher *minimum* INT and CHA don't matter at the maxima; the Cluebook's own sample parties use
  Qualinesti). Either is Jeremy's party: if the screen offers only one, take it.
- *Seen* (Player 349): **MODIFY takes DEX 19 for elves**, stops a female elf's STR at 16 and a human's DEX at 18; a
  male elf mage's STR is 18 plain. The knight's only alignment is LAWFUL GOOD.
- **HP** (*seen*, Player 349): the top of the books' dice plus CON: knight 1 = 28, fighter 2 = 28, White mage 2 = 12.
- **Starting XP** (*book*, Journal p.7 and p.57; the shipped party agrees, `champions-changes.md` section 2): the knight
  2,500 (Crown 1), the fighter 2,001 (2), the clerics 2,000 (good 1), the mages 5,000 (White 2). Starting money
  (*seen*, Player 350): **61 steel for all six**.
- **Gear the knight starts with** (*book*, p.9): plate mail, long sword, shield.
- **Party order** (ALTER ORDER, sets the start in combat, *book* Journal p.13): SIR LOIN, AXEL GREASE, BAND AIDA,
  BOO BEGONE, MOONSHINE, LUNA TICK. The knight leads (krynn-party.md: his leadership roll needs him in the fight).

**The first armoury** (at the first outpost, before Throtl; *book*, Journal p.11's list, adapted to this party).
*Seen* (Player 350): it sells **ring mail at best (8 steel; no plate, no banded)**, long sword 7, short bow 10, 20 arrows
1, mace 2; with 61 steel the list below runs out early: the swords and maces first, armour after the caravan's loot.
Pool the money (not on the knight: section 2's tithe) and buy in this order until it runs out:
1. AXEL GREASE: the best armour the money allows (plate, else banded, else the book's ring mail), a shield, **two long
   swords** (a dying baaz can keep the weapon that killed it until the fight ends: carry a spare, *book* Journal p.11,
   Cluebook p.54), a short bow and 80 arrows.
2. SIR LOIN: a second long sword, a short bow and 80 arrows (he has plate and shield).
3. BAND AIDA, BOO BEGONE: the best armour, a shield, **two maces**, a staff sling (clerics: crushing weapons only).
   Maces and flails do full damage to skeletons and skeletal knights (swords and arrows half, *book* Cluebook p.58).
4. MOONSHINE, LUNA TICK: two quarterstaffs and darts (the book says 100 between them).
5. Ready the melee weapons (the book: melee readied, not the missile weapons; ready the arrows too).

**The mages' spell books** (White Robe list, *book* Journal p.54). *Seen* (Player 350): **the grimoire comes full, no
pick**: Detect Magic, Enlarge, Magic Missile, Read Magic, Sleep (Enlarge is a Red spell: a mage keeps spells learned
before joining an order, *book* Journal p.15). The order below is for scrolls and training: **Read Magic** (needed to read
the four White scrolls the route finds: section 3), **Sleep**, **Magic Missile**, **Charm Person** (MOONSHINE) / **Shield**
(LUNA TICK), then Detect Magic, Protection from Evil, Friends. White Robes **cannot** learn Knock, Haste, Enlarge,
Invisibility, Mirror Image, Strength, Slow, Dimension Door or Fear (Red only).

**At each training, one new spell each** (*book*, Journal p.15; the White Robe table, p.57):

| Mage level (XP) | Slots 1/2/3/4 | MOONSHINE | LUNA TICK | Why |
|---|---|---|---|---|
| 3 (10,000) | 2/1 | Stinking Cloud | Stinking Cloud | the Cluebook's answer to baaz, kapaks, sivaks and black dragons |
| 4 (20,000) | 3/2 | Charm Person if not yet, else Protection from Evil | the same | Charm on enemy priests and mages (Cluebook O13, K21); not on elves |
| 5 (38,000) | 4/2/1 | **Fireball** | **Fireball** | the Ogre Base's aurak wants "more than two Fireballs" (H15); Gargath and Jelek's caster knots |
| 6 (55,000) | 4/2/2 | Hold Person | **Dispel Magic** | Dispel frees a held or charmed member (Cluebook B11, C5) and strips an aurak's Fire Shield |
| 7 (100,000) | 4/3/2/1 | **Ice Storm** | **Ice Storm** | no save, passes Minor Globes; the dragons (Cluebook: every dragon's best spells) |
| 8 (200,000) | 4/3/3/2 | Minor Globe of Invulnerability | Lightning Bolt (only where it can't bounce onto us, card 13) | the final fights' casters |

The scrolls (section 3) may give some of these early: scribe them, and spend the training pick on the next line.

**The clerics' spells** (*book*, Journal p.17, p.53; good cleric table p.57; WIS 18 adds 2/2/1/1 where the level
allows): at level 1 each memorizes **3** first-level spells. Start: BAND AIDA **Bless, Protection from Evil, Cure
Light Wounds**; BOO BEGONE **Bless, Protection from Evil, Cure Light Wounds**. FIX in camp casts the cures for the
party anyway (it memorizes Cure Light Wounds in place, *book* Journal p.11), so combat spells are what to keep.
The gods' extra spells (Mishakal: Charm Person, Remove Curse, Bless; Majere: Silence 15' Radius) come as a
"Special" row on the memorize screen (*book*, Rule Book p.7); *seen* (Player 350, cleric 1): **Mishakal's SPECIAL is
Remove Curse, Bless and Charm Person, each once; Majere's Silence 15'**, on top of the normal slots. Charm Person on an
enemy cleric works (A5, B5, *seen*). Only the listed specials go in those slots (*book*, Rule Book p.7).
At cleric 3 (7,500): **Hold Person** on both (2 each); **Resist Fire** and **Resist Cold** are cleric spells too: the
dragon and death-knight fights want them on every member (section 2).

**Knightly orders: move up as quickly as possible** (Jeremy, 2026-12-19 19:4x: "I always moved up as quickly as
possible"). SIR LOIN starts a Knight of the Crown (no order screen at creation, *seen*). At **every hall visit**: Hall
→ KNIGHT CHANGE CLASSES (the Rule Book's KNIGHT CHANGE ORDER) → SIR LOIN → Sword; once a Sword knight, the same for
the Rose. Don't grind for it; just ask each time.
- **What the books require** (*book*, Journal p.9, Rule Book pp.3, 9): a Crown or Sword knight "of sufficient level"
  (the Rule Book: "of sufficient experience") with the next order's minimum scores: Sword STR 12, INT 9, WIS 13, DEX 9,
  CON 10; Rose STR 15, INT 10, WIS 13, DEX 12, CON 15 (SIR LOIN passes both). **The level or XP is not printed.**
  The advancement tables (p.57) start the **Sword's table at level 3 with 12,000 XP** and the **Rose's at level 4 with
  27,000 XP** (the Crown's level 3 begins at 10,000, level 4 at 18,500).
- **The Sword's bar, measured** (*seen*: main chat 269, DOSBox with SIR LOIN's record poked in a lab copy, board
  2026-12-20 03:25): **knight level 3 or more AND 12,000 XP or more** (level 3 with 12,000: yes; 11,999: no; level 2
  with 40,000: no; level 4 with 2,500: no). Second look, in play: refused at Crown 3 with 10,625 XP (Player 361),
  **taken at Crown 3 with 20,673 XP** (Player 366, the first hall visit after C20). CHANGE writes only the order; level,
  XP and HP stay. Done: SIR LOIN is a Sword knight 3.
- **The Rose's bar: estimate** (not measured): knight level 4 and 27,000 XP (the Rose table's first row, by analogy with
  the Sword's). **Petition at every hall visit** from Sword 4 on; **petition first, then train**. Record level, XP and
  the answer at the first yes and the last no (board → strategist).
- **The tithe** (*seen*, main's ECL read): a Sword or Rose knight with 20 steel or more gives all but 20 at every
  outpost entry (a Crown knight a tenth): keep all money off him (LUNA carries it since Player 366). The Sword and Rose knights cast cleric spells from level 6 (Rose: two 1st-level at 6-7).
- What the move costs: the Sword and Rose tables need more XP a level than the Crown's (Crown 7 at 140,000, Rose 7 at
  200,000); Jeremy's rule stands.

## 2. The route (the Cluebook's order; *book* unless marked)

**Rules for the whole game**

- **The moons** (*book*, Journal p.16, Rule Book p.4). Both mages follow **Solinari** (the white moon, shown at the
  top of most screens). Low sanction (new moon): saves -1, effective level -1, no extra spell. Waning: normal.
  Waxing: +1 spell. High sanction (full): saves +1, **+2 spells** of any level the mage casts, and +1 effective level
  (only at mage level 6+ with INT 15+: both qualify then). **The cycle** (*seen*, main's 45-day count,
  `champions-changes.md` section 6): **Solinari 36 days, four phases of 9 days** (new, waxing, full, waning); Lunitari
  8, Nuitari 28 (they don't matter to White Robes). So Solinari is full 9 days in 36 and waxing 9 more: from new, the
  wait for waxing is at most 9 days. **Moon bonus spells lapse when the phase ends** (*seen*, Player 358: a memorized
  bonus Sleep vanished; REST then showed 0): count free slots before a rest, and fight the set fight inside the phase
  the spells were memorized in. The Player: **a set fight that can wait for a better moon waits** (krynn-party.md):
  rest in a safe room until Solinari is waxing or high, re-memorize (the extra spells come with the moon), save,
  go. The Cluebook says the same at Throtl's catacombs (C6: "rest enough so that the moons cycle to your favour").
  **Record** Solinari's phase and the game's date at every set fight and every long rest (`progress.sh` detail):
  main needs the cycle lengths, and three or four records give them.
- **The knight's tithe** (*book*, Journal p.9; *code*: a script at every outpost's entry, ECL1.17). On entering an
  outpost a Crown knight gives 10% of **his own** money (a Sword or Rose knight all but 20 steel). **Before walking
  into any outpost, TRADE SIR LOIN's money to another member** (View → TRADE). Outposts in the game: the first one
  (below Throtl), the second one (between Gargath and Jelek), and the Southern Outpost once freed (I). The vault
  (outpost menu: VAULT) keeps money in lots of 100 steel for a 20-steel fee: use it only for weight.
- **Money:** steel. 1 steel = 2 platinum = 2 iron = 5 bronze = 10 copper = 50 silver (*book*, Rule Book p.4).
  Identify at an armoury: 100 steel. Training at a hall: **free**, one level a visit, XP cut back to one short of
  the next level (*book*, Journal p.7). Temples heal and cure for a fee.
- **Where to train, heal and shop:** each outpost (INN HALL COMMANDANT ARMOURY TEMPLE VAULT BAR, *code* ECL1.17);
  Sanction's hall (L2), magic shop (L13: Potions of Healing, Wands of Magic Missiles) and weapon shop (L15: composite
  bows); Jelek's armoury (F4: composite bows, dear) and magic shop (F5: a Wand of Magic Missiles if affordable);
  Kernen Square's hall (R12: the last). On the overland, travellers may offer a camp, a merchant's wares, a
  cleric's healing, or **training** from an aged band (*code*, ECL1.16's text): accept all of them.
- **The overland:** goblins near Throtl, harder bands east and near Sanction (draconians, giant spiders, hill giants).
  Don't wander east before the commandant sends the party (Cluebook p.4). Near a level, the overland's weaker bands
  are a safe way to the last few XP. **Don't enter Kernen from the overland** (endless patrols; the way in is the
  citadels, P-Q).
- **Random patrols** in every area are **limited** and **reset on leaving** (each area's count below). Leaving to rest
  or train costs a fresh set: worth it when spent (Cluebook A, "resetting the patrols is not as bad as losing one or
  two characters").
- **Enemy names tell their level** (Cluebook p.4): Warrior F3, Evil Fighter F5, Evil Champion F7; Black Robe Mage
  M3 (casts **Charm Person**), Thaumaturgist M5 (Lightning Bolt), Enchanter M7; Cleric C3 (**Hold Person**), Evil
  Curate C5, Evil Priest C7; Rogue Warrior / Elvish Rogue / Elvish Mage elf F/M 3/5/7 (Charm); Elvish Killer F5,
  Elvish Fighter F7; Elvish Priest / Curate / Slayer elf C3/5/7. **Elves are nearly immune to Sleep and Charm**
  (ours too). Every human caster is a round-1 target (card 5).
- **Draconians: the table in section 2a.** (Strategist 4's line, kept for the source:) (Cluebook pp.54-55): all resist magic somewhat. **Baaz**: weak; Sleep works; the weapon that kills
  one may stay in it until the fight is won (carry a second, re-ready it after). **Kapak**: a hit paralyses (save:
  **Bless and Prayer before the fight**); its death leaves an acid pool (1-6 a step: don't walk through). **Bozak**:
  a caster (Lightning Bolt, Slow, Magic Missile): hit it before it casts; **explodes on death** (1-6 to everyone
  adjacent): kill it with spells or missiles, not with the front rank on it. **Sivak**: three attacks, the hardest
  hitter. **Aurak**: Fire Shield (Dispel it), mind control on level 7 and below; killed, it returns at 20 HP; killed
  again, it becomes a ball of lightning and then explodes: **step one square away** before it does.
- **Undead:** immune to Sleep, Charm, Hold Person and Stinking Cloud. BOO BEGONE (Majere) turns as a cleric two levels
  higher (Cluebook pp.57-59): skeletons automatic from her level 2, ghouls automatic from 3, ghasts likely from 3
  and automatic from 6; skeletal knights only on a lucky roll at 6+; the death knight never. Turned undead give
  no XP (Cluebook p.59); card rule (board, Jeremy 2026-11-26): TURN against the dangerous ones (ghouls, ghasts),
  fight the weak ones.
- **Poison** (giant centipedes, giant snakes, spiders) kills outright. **Never cast Slow Poison** away from a temple
  (it delays death and the character then dies outright; elves can't be raised): Neutralize Poison (the two scrolls
  at A9; a 4th-level cleric spell: good cleric level 7) or a temple (Cluebook p.52). The Periapt of Proof vs. Poison (F14) goes on the front fighter.
- **No thief in our party:** the traps (A17, A21, A22, M9) are found by any member's chance or the clerics' Find Traps
  (cleric 2nd level, camp); removing them gives a few hundred XP; springing them costs some HP. Larcent trips A17
  harmlessly. Nothing on the main path needs a thief: the Kernen book (S9) opens with the key from S11.
- **Elves can't be raised:** every death is a reload anyway (card 14).

**0. The start, the caravan and the first outpost** (*code*: ECL1.36, ECL1.16, ECL1.17; Cluebook p.3, the story)
1. *Seen* (Player 350): **the game opens at the first outpost** (the commandant's orders first; the armoury open).
   Sir Karl Gaardsen, a Knight of the Rose, is the party's patron (the story, Cluebook p.3).
2. **The first patrol** is the **first step onto the overland**: draconians massacring a settlers' caravan; *seen*:
   **4 baaz (2 HD, 9 HP)**; a Sleep took 2, none resisted. An aurak takes a book and Dimension Doors away: let him.
   A survivor asks for an escort: **YES walks the party straight into the outpost, so SIR LOIN's tithe on the loot
   can't be dodged by a trade on the way: at the loot screen TAKE with another member selected** (*seen*).
3. **The first outpost:** the commandant's office: Sir Karl's first order is to patrol Throtl; buy and ready gear at
   the armoury (section 1) and memorize before going out. When the party reports (the order and triggers **open**:
   follow the script's prompts), Sir Karl kills the commandant, a sivak, and sends the party to find Caramon in
   Throtl. Rest and train here; the temple heals.

**A. Throtl** (the abandoned hobgoblin city, north-east of the first outpost). 6 random patrols (reset on leaving):
rats, centipedes (poison), hobgoblins, skeletons, zombies, ghouls, baaz, evil clerics and black-robe mages.
**Safe rest: A9** (after its fight). **Rule: once Larcent (A19) or the kender (A20) has joined, don't leave Throtl
until Caramon is found (A13):** leaving loses them for good.
1. **A1, the gate:** hobgoblins, hobgoblin leaders and 4 warriors: a set fight. Sleep (all four casts), then hold or
   charm what's left (Cluebook).
2. **A9** first (the first of these rooms entered): a cleric and 5 skeletons; the treasure: steel, Shield +1, a
   Potion of Healing, **two scrolls of Neutralize Poison** (keep for poisoned members). Then rest here as needed.
3. **A20:** the kender offers to join: **accept**. **A19:** Larcent Strangbourn, a Solamnic knight: **accept** (he
   trips A17's trap harmlessly and helps at A18). **A23:** a soldier asks to join: **refuse** (the fight here is
   smaller than the one he brings at A19: a 7th-level fighter and many hobgoblins). Two NPCs at most: kender and
   Larcent.
4. **A17** (gas trap: Larcent with the party) and **A18:** 5 hobgoblins, 2 baaz and a cleric (if A17 was sprung):
   steel and gems. **A11:** hobgoblins and 2 clerics: kill or sleep the clerics first (Hold Person). **A16:** the
   ambush from above: 5 baaz, 3 warriors, 2 clerics and a **black-robe mage (Charm)**: every spell; the mage first.
   **A8** (optional: 2 baaz, 4 hobgoblin leaders, 3 warriors; EAVESDROP first; may leave). **A2** (optional: leave,
   no fight). **A4:** zombies and rats. A14, A15: a mage scroll each (A15's is White: Read Magic).
5. **A13, Caramon:** his story; the NPCs leave with him; **3,000 XP each**.
6. **A5, the key:** a cleric (Hold Person: hit him every round), many skeletons and 2 zombies: BOO BEGONE turns.
   The key opens the temple (A25, the secret entrances). Go back to the outpost to train if levels are due (the
   Cluebook: train before the catacombs).

7. **Seen in Throtl** (Players 351-357; won): **A1** a Sleep 3x3 took 8 at once (3 warriors + 5 hobgoblins), three
   Sleeps took all 15. **A4:** LEAVE doesn't escape (the rats follow). **A9:** the door is locked: BASH. **A16 springs
   at 3,9** on any walk through it (foes mixed with the party; the clerics' Hold Person goes off in round 1: two
   members held before the Sleeps took them). **A17's trap springs silently crossing 0,8; A18 comes at once on 0,7**
   (save before 0,8). **A21 (2,5) is a pit** (6 HP to four) with a patrol. **A23: NO to the soldier starts his fight
   then and there** (soldier F7 42 HP AC 1 + 6 hobgoblins; won; plate mail): refuse anyway (Larcent and the kender stay
   the two NPCs), ready for it. **A5:** BAND's TURN (cleric 1) routed all 9 undead; BAND's Charm took the curate; the
   key is "in the cleric's robes" after the treasure. **A13:** +3,000 each; the kender and Larcent leave. Patrols met:
   6 (rats, hobgoblins, undead, 2 black-robe mages with warriors and baaz). The way out: 7,15 S, NO = the overland;
   the outpost is Down, Down, Left (back: Right, Up, Up).

**B. Throtl Temple.** 8 random patrols (more if B3's cleric goes free). **Safe rest: the inner temple after B5.**
1. **B2:** PARLAY **SLY**: a useful letter and no fight (NICE or MEEK: thrown out; anything else: 2 black-robe mages,
   2 clerics, 3 warriors).
2. **B3:** a lone cleric: **THREATEN** and tie him up (let go, he raises the patrols).
3. **B4:** 6 baaz (the inner temple's door). **B5, the altar:** an evil curate, 3 black-robe mages, 2 clerics and 5
   baaz: **the first hard fight**. Save before; doorstep Bless and Protection from Evil; Sleep, Magic Missile on the
   mages, holds on the clerics. **1,000 XP each**; 350 steel, a gem, a Potion of Extra Healing, a **Flail +1**.
4. **B8** (5 draconians with eggs), **B9** (a curate and 6 zombies: 10 Arrows +1, a **Potion of Speed**), **B7**
   (optional: 2 clerics and 4 baaz, more information), **B6** (optional undead patrol), **B11** (an ambush: a cleric's
   Hold Person goes off before ours act; the Cluebook's answer, Dispel Magic, comes at mage 6 on LUNA TICK; until
   then, cures and blows, and the held member is guarded). **B10:** down to the catacombs (only after B5).
   **Train at the outpost before the catacombs** (Cluebook).

5. **Seen in the temple** (Players 357-360): **B11 fires on the first step into the temple (8,6, from 7,6 E)**: the
   cleric held three members before we acted; TURN and a Sleep on the cleric won it. **B2:** WAIT, PARLAY, SLY: the
   letter (LEAVE, not Return, after it). **B3 at 14,8** (from 14,7): THREATEN. **B4 at 12,4 from 12,3** (locked: BASH):
   6 baaz (9 HP AC 4). **B5 is the step S from 12,6**: baaz in row 13, the curate (C5 20 HP) and 2 clerics and 3 black
   robes behind them in rows 13-14, the party in rows 11-12. **Won at the 4th try** with PfE on all six, Sleep on the
   Hold casters first (not on baaz), Charm on a cleric, Silence on the curate (README 'Player 360'); tries 1-3 lost
   round 1 to the clerics' Hold Person. +1,567 XP each. **Until B5 is won, B8, B9 and B10 don't fire.** **B8 (9,2)**:
   5 baaz. **B9 (8,1, from 8,2 N)**: the curate 9-11 squares away, 6 zombies: Magic Missile reaches him; TURN the
   zombies. **B10 is the door in 9,0's N wall.**

**C. Throtl Catacombs.** 8 random patrols. **Safe rest: C6, unlimited.**
1. **C2:** an ambush: warriors and 2 black-robe mages. **C3:** a cleric and undead (information). **C4:** 7 baaz.
2. **C5:** 5 warriors, 2 clerics, a black-robe mage: the mage first (Charm: Charm or Dispel back, or hold the charmed
   member). **The map to Gargath Keep.** Then **C6:** 500 steel, 2 gems, a Hoopak +2 (kender only: sell), a Potion of
   Invisibility, **a Wand of Ice Storm**, **Bracers AC6** (a mage). Rest here until Solinari is high.
3. **C9** (search: Chain Mail +1). **C11:** the illusion ambush (an INT roll wakes the party; else a heavy penalty
   all fight): 5 baaz, 4 warriors, 4 hobgoblin leaders, 2 black-robe mages: **1,000 XP each**, 6 gems, 3 jewelry,
   a Potion of Healing, a **Ring of Protection +1**. The wand if needed.
4. **C12-C13:** 6 warriors, 4 baaz, a cleric and a black-robe mage; **let none escape** (C14-C16 grow if any does):
   Sleep and Stinking Cloud early. **C19:** many hobgoblin leaders, 5 warriors, 2 black-robe mages: **form a line and
   wait** (the fighters come first, the mages after).
5. **C20, the gate:** hobgoblins and **2 white dragons**: clerics' **Resist Cold** on all before; the **Wand of Ice
   Storm** on the dragons (they're hard to hit). **4,000 XP each.** Report to the first outpost: the eggs; the
   second outpost is next.

6. **Seen in the catacombs** (Players 361-363): the party lands at **0,0**; **C2 = 1,0** (7 warriors F3 18 HP AC 3,
   2 black robes; mixed with ours). C3 = 8,1 (7 skeletons, 4 zombies, a cleric: TURN cleared the undead). C4 = 4,2
   (7 baaz: the killers' swords were unreadied after the fight). **C5 = 4,3: 5 warriors, 3 clerics, 2 black robes**
   (one cleric and one mage more than the book; a pair behind a wall). **C6 = 5,4** (locked: BASH): the treasure and
   "a safe place to rest". Rests at 1,0 and 5,2 went undisturbed twice. **C9** = 1-2,3-4 (SEARCH: Chain Mail +1);
   **C10** = 0-2,6-7: **leave SEARCH off** (8 rats + 10 skeletons, nothing else). **The lower catacombs are reached
   only by the teleports** (step E off 15,1 → 0,3; W off 0,8 → 15,4): C6 → 15,1 → 0,3 → C9 → 0,8 → 15,4 → **C11 at
   13,5** → C12 8,5 → **C13 7,4** → south (C14 10,9, C15 10,7, C16 11,11 only if a C13 foe flees) → **C19 3,15** →
   **C20 1,9** (Player 363, from the ECL; the plans in `champions-fight-plans.md` 9). Patrols met: 5 of 8; **the
   catacombs' patrols carry 2-3 clerics (L3) whose Hold Person in round 1 lost one fight** (reloaded): the casters are
   still every fight's first target.

**The second outpost** (between Gargath and Jelek; Sir Karl meets the party there). From here the commandant's
missions come in order (*book*, Cluebook G-J; *code* ECL1.17's duty roster): Gargath, Jelek, then the tomb (G), the
ogre base (H), the Southern Outpost (I), Sir Karl's kidnapping (J), Sanction (L). Each new mission is given on a
re-entry: walk out and back in when the next is due.

**D. Gargath** (the town). 7 random patrols, dangerous (evil fighters with thaumaturgists, elvish curates, ogres,
ghouls, elvish killers, draconians). Rest: D6 (safe for a while, if the resistance leader was followed), the inn (D5).
1. **D1, the gate:** guards ask: claiming to be tradesmen needs a high-CHA bluff (SIR LOIN, CHA 18), but the guards
   are fought on the way out anyway: **fight them** (4 evil fighters, 4 ogres, 2 **elvish rogues**, Charm: the rogues
   first; elves resist our Sleep and Charm: holds and missiles).
2. **D2:** the resistance leader: **follow him**, **take the hoods** (the draconian disguise for D9). **D3:** the
   tavern: **the first tavern tale** gives the unit number for D7 (in the Cluebook; the Player reads it on screen).
3. **D7:** the officers: bluff with the unit number, eat, then **attack after dinner (surprise)**: 3 evil fighters,
   2 evil curates, 2 thaumaturgists: missiles and Magic Missiles on the casters. **Plate Mail +1 and Gauntlets of
   Ogre Power** (18/00).
4. **D4** (optional barracks: 7 elvish killers, 4 evil fighters, 2 thaumaturgists with Lightning Bolts; parley costs
   half the money). **D9** (hooded: 4 baaz, 3 kapaks: Bless first, against paralysis). **D11** (5 skeletons, 2 **giant
   snakes**, a curate: Neutralize Poison scrolls ready; 500 steel, gems, jewelry). **D12, D14** (draconians and
   elvish killers: their two-handed swords). **D16** (optional: 5 ogres, 3 evil fighters, 2 elvish rogues).
5. **D15, the Keep's real gate:** 4 kapaks, 3 baaz, **4 thaumaturgists**, 2 elvish rogues: **"a tough fight"**: save;
   Prayer and Bless; the Potion of Speed on the best fighter; Charm on a thaumaturgist (Cluebook).
6. **Seen in D (Players 367-369):** entering a town from the overland costs **12 hours** (camp buffs cast outside are
   gone at the gate: cast them inside, one step before); after D1 the upper gate house **drops rocks** (1d6 each: an
   unconscious member can die: cure before walking on); D7's casters are elvish curates (C5, 20 HP) and thaumaturgists
   (M5, 13 HP): two clouds took all seven; D11 is **7 zombies, 3 giant snakes, an elvish curate** (the ECL): its Hold
   Person decided the lost try: **the curate first**, and **Snake Charm** (cleric 2nd level; the Cluebook names it
   for the Keep's snakes) on the snakes; a broken rest **drops every memorize queue** (queue again).

**E. Gargath Keep.** 6 random patrols. **Safe rest: E13.** Fight plans: `champions-fight-plans.md` 11.
1. **E1:** 2 kapaks, 3 baaz, 4 elvish killers. **E2, E5:** 5 evil fighters, 2 thaumaturgists, 2 evil curates (the
   curates first). **E3** (a thaumaturgist, 4 evil fighters; eavesdrop first). **E4, E11** (loot: attack first for
   surprise at E11). **E9:** 4 kapaks (leave or fight). **E12:** zombies, ghouls, ghasts and a curate (leave unless
   ready: BOO BEGONE turns).
2. **E8:** the Castellan: **speak to him** (needed for the secret door at E15). **E10:** a conversion in progress:
   evil fighters, thaumaturgists, curates, kapaks: Stinking Cloud, holds on the casters. A White scroll.
3. **E13:** the Dragonlance is gone: take the **Longsword +1/+4 vs. reptiles** (draconians and dragons), **leave the
   two-handed sword** (cursed berserker). Rest here.
4. **E14-E18, the chase:** Myrtani flees with the Dragonlance; waves of baaz and kapaks (E14, E15, E16, E17) with no
   rest between: save at E13 first. **E18:** **3 black dragons**: Stinking Cloud and melee; acid breath: spread out.
   **5,000 XP each.**

**F. Jelek** (only after all of Throtl). 5 random patrols (all dangerous: casters). **Safe rest: F11, without Skyla.**
Fight plans: `champions-fight-plans.md` 12.
1. **F1:** Skyla joins by force (leaves at every random fight, spoils rests). Go straight to **F6/F7, his ambush**
   (save first): 6 evil fighters, 4 elvish rogues, 3 evil curates: seven casters: doorstep Bless and Prayer, Magic
   Missiles and arrows on the casters, every spell. Mysellia (the resistance thief) helps; **accept her** after.
2. **F10-F11:** the safehouse (Mysellia with the party, or the password in the Cluebook): rest. **F9** the gravedigger
   (without Skyla). **F8:** Sir Lebaum's office (information).
3. **F13, the silver rose** (for Sir Karl): **3 black dragons**: Fireball, Stinking Cloud. **F14:** zombies, 2 ghasts,
   2 ghouls: **Scroll of Protection vs. Dragon Breath (keep for S6, the last fight), Wand of Fireballs, Periapt of
   Proof vs. Poison.** F15: the back exit.

**G. The Tomb of Sir Dargaard** (given at the second outpost after Throtl and Gargath; any time before Sanction ends).
**Needs the knight: SIR LOIN answers both questions (G4, G5) and walks the three rings of fire (G10, G12, G15: the
third heals him).** The answers: the Player, from the Cluebook in `.lab` if printed, else on screen. Nowhere safe to
rest until the spirit (G8); leaving to rest and coming back is allowed.
1. **The test of honour:** G17, give something other than "nothing" (**money**: the cheapest: carry little in);
   G20, take the sword **on the right** (+5); G22, **give it up**. G23-G27: **take nothing.**
2. **The test of battle:** G30, the roof falls (half HP), then **4 skeletal knights** (no Sleep, Charm, Hold or
   Cloud; maces, flails and magic swords; fall back through the doorway and surround them). Leave to heal, save,
   come back. G31: rats, centipedes, mobats (Sleep). G32: **4 undead dragons** (no breath; Fireball then melee; the
   Flail +1 with the Gauntlets).
3. **G8:** the spirit: **Longsword +2, the Girdle of (Frost) Giant Strength, six suits of Solamnic Plate (knights
   only: one for SIR LOIN)**; he heals the party. **Best with Fireball on both mages** (mage 5).

**H. The Ogre Base** (given on the next entry to the second outpost after the tomb's message; before Sanction ends).
**Diplomacy: the alliance with Gravnak is worth the most fights later** (R2, S1). 8 ogre patrols (parley with the
old ogre's sign). Rest: any building, not safe.
1. Enter a building at once: the old ogre's secret sign (H1). **H8:** Morog's guards: the **evidence** inside. H9:
   search: **8,000 steel**.
2. **H15, the assassins:** the party's **first aurak**: save; Bless, Prayer (Haste is Red-only: the Potion of Speed if
   kept); **more than two Fireballs** ready. Then **H3, the meeting:** **greet, don't attack**: with the evidence,
   fight beside Gravnak against Morog; **ally with Gravnak** (H4).

**I. The Southern Outpost** (given on the next entry after the ogre base's message). Jadefang (a green dragon) holds
it with sivak-led patrols (unlimited; **don't raise the alarm** until it must be). Rest: indoors, briefly.
1. **I1:** escorted to the commandant. **I4:** the hiding guard: **listen**: a map, **1,000 XP each**. **I8:** the one
   guardpost to attack without the alarm. **I10:** free the children (draconians). **I7:** free the guards:
   **35,000 XP each** (and the patrols shrink). **I11:** listen at the back door: **5,000 XP each**; then (or surprise
   attack) many evil champions, a sivak, 2 evil priests, 2 enchanters: Fireball and Ice Storm on the casters.
   **I22:** an ambush: **1,000 XP each**. I21: a White and a Red scroll, a Potion of Extra Healing (the treasure also comes with I13).
2. **I13, Jadefang:** a green dragon, 4 sivaks, many evil champions: "the most difficult fight yet": save at I12;
   Prayer and Bless; **kill Jadefang before he breathes** (poison gas, 56, a save halves). **Mace of Disruption.**

**J. Neraka City and Base** (after Gargath, Jelek and the Southern Outpost's message: Sir Karl is kidnapped).
**Before the commandant's office: inn, hall and armoury** (after it, no rest or training before Neraka). Go **with
Maya** (a silver dragon: let her at the guards). 9 random patrols. Rest: the city only, never safe.
1. J5, J6, J8, J9, J12: baaz, **bozaks** (Lightning Bolt; they explode) and kapaks. J13: papers. **J7:** Sir Karl
   dies on the stairs; Maya leaves. The stairs lead to the prison.

**K. Neraka Prison.** 5 random patrols. Rest: anywhere, may be interrupted.
1. **Free every slave** (K5 Tanis, K8, K9, K12-K17), then **leave by the back exit** (K23; the goal text says "#25,
   the south-west exit": the same door, **open** which number) or the slaves die.
2. **K21, the Prison Lord** (a high-level fighter with magic items, evil fighters, thaumaturgists, evil curates):
   **before K22**; save; Bless, Prayer; Charm on a caster, Fireball and Ice Storm (or the wands). Longsword +2,
   Shield +1, 2 random items. **K22: the green dragons** ("can kill the party outright"): spread out, big spells
   first. K20: jewelry under a roof fall and centipedes.

**L. Sanction Docks** (after Neraka). West: unlimited minotaur patrols; east: 8 patrols (evil champions and priests,
ogres, enchanters, elvish mages). **Safe rest: the inn rooms (L16)**; **hall L2**; magic shop L13; weapons L15.
1. **L14, the "recruiting officer"** (a dark elf): talk **SLY** for information, then the fight: an elvish mage, 7 evil
   champions; a random magic item.
2. **L3-L7:** the woman carried off by armoured minotaurs: free her (L6). **L20:** she gives **the amulet** (the way
   into Huerzyd and Duerghast).
3. **L21-L23:** catch and question the three pickpocket thieves → the sign for **L18** (5 evil champions) → **L19:**
   wizard-locked ("difficult for all but the strongest fighters, or Knock"): **SIR LOIN (18/00) tries**; gems,
   **Bracers AC4, a Necklace of Missiles.**
4. L9: the bridge to Duerghast is destroyed (4 sivaks, 5 kapaks); the way is through Huerzyd (L10 with the amulet).

**M. Temple of Huerzyd** and **N. the Shadowpeople's tunnel.** 4 patrols (sivak-led), 3 mobat patrols in the tunnel.
**Safe rest: M16.**
1. M3: two scrolls (a White one). M4: baaz, a bozak, a sivak. **M7:** 4 baaz, 3 kapaks, 2 sivaks, 2 bozaks (Lightning
   Bolts: keep off walls that bounce them): save; prepare. M9 (gas trap; 2 random items), M11 (search the statue of
   Paladine: 2 random items), M13 (search: 2 random items). **M17:** the Ancient Revered One: 3 random items; the way
   into Duerghast (M18).

**O. Temple of Duerghast.** 7 patrols (draconians, skeletal knights). **Safe rest: O7 and O11.** O14 is a door back to
Sanction: **go out, train at L2, identify, shop, come back** before Sir Lebaum (Cluebook).
1. **O4:** 5 sivaks, 3 evil champions, 2 evil priests (rescue). **O6:** 6 evil champions (attack at once).
2. **O7, the Dragonlance:** the door is **wizard-locked ("use a Knock spell")**: **White Robes can't learn Knock**
   (section 4). Many bozaks, sivaks and kapaks; the treasure: **the Dragonlance, Ring of Protection +2, Cloak of
   Displacement.** Save after.
3. **O10, Skyla:** 5 evil champions, 2 enchanters, 2 evil priests: everything (rest at O11 after). O11: Plate +1,
   Shield +2, Longsword +3, Mace +2.
4. **O13:** 6 sivaks, 4 bozaks, 2 evil champions, 2 evil priests ("more dangerous than Skyla"): save; Charm the priests.
5. **O15:** **2 adult blue dragons** (Lightning breath: kill them in a round; keep members off walls: a bounced bolt
   kills): the Dragonlance does the wielder's HP in damage. A 2,500-steel sapphire.
6. **The point of no return: O16-O17.** Entering the arena (O16) commits the party to Kernen (no shop until the end,
   though Kernen has a hall): **keep a save from before.** **O17, Sir Lebaum** (death knight; 3 minotaurs; up to 4
   ghasts gated in): **Resist Fire on all six** (clerics: he opens with a huge Fireball), Bless and Prayer; **no single-
   target spells at him** (he reflects 11%); melee hard. Wand of Lightning, Wand of Paralysis, Two-Handed Sword +3.
   **O18:** a blue dragon, then a draconian band; the gold dragons carry the party off.

**P. The (first) Citadel.** Tasslehoff joins. Archers in the open: **get into the north (main) tower.** 5 outdoor
patrols, 8 in the towers. Rest: the Windcaptain's Chamber only (P20, briefly).
1. P13: the main tower's guards; climb the **eastern** staircase. P20: the guards, then humans with evil curates; a
   mage reads Tasslehoff's scroll; a second wave; the crash.

**Q. The Second Citadel.** No rest; 5 strong patrols. **Q9:** fight the guards for their uniforms (the disguise);
**Q3** guards (surprise) → **Q10** treasure (random items); **Q8:** the red dragons fly the disguised party down
(without the disguise: hostages; without either: 30-180 HP each).

**R. Kernen Square.** 7 patrols (human, ogre, draconian; disguise parleys). Rest: indoors, not safe.
1. Weaken the gate (R2) before attacking it: **R4** encourage the humans' rebellion (**SIR LOIN** speaks, CHA 18);
   **R7, R8** drink with the draconians and **start the fire** (both barracks); **R9** Gravnak (if allied); **R10**
   the imitation crown → the guards, then tell **R11**, the old red dragon (don't fight him).
2. **R12, the hall:** the last levels. **R2, the gate:** red dragons, sivaks, bozaks (fewer after 1): mass spells.
   With the ogres, rest under guard after. Save before the base.

**S. Kernen Base (Myrtani's stronghold).** No way back. 5 patrols (red dragons, draconians). Rest: S3 only, briefly.
1. **S1** (an aurak, sivaks, red dragons; the ogres hold the dragons): save; the aurak first. **S2** (an aurak). **S3:**
   take the gems, jewelry, the best coins, **Gauntlets of Ogre Power, Two-Handed Sword +2**; rest, FIX, memorize.
2. **S11** (LOOK: the key) → **S9** (the book: the salve's recipe) → **S10** (the lab makes and applies it) → S13
   (the guardian) is passable. S4 (an aurak), S7 (human casters).
3. **S8, the Dragon Master** and young dragons: Fireball; Plate +1, Longsword +1, Shield +1. Rest; **save before
   the tunnel** (after it, two fights without rest). Cast **Resist Fire on all six, Bless, Prayer** (Haste: Red only).
4. **S5, Myrtani** (an aurak) and draconians; Tasslehoff heals after. **S6, the last fight: 3 huge, very old red
   dragons.** The Dragonlance's wielder reads the **Scroll of Protection vs. Dragon Breath** and stands in sight; the
   others go to the far corners out of the dragons' sight. Without it: Resist Fire on all (cast before S5), one
   dragon at a time, every item.

## 2a. Draconians and Krynn's quirks (what a Forgotten Realms player wouldn't expect)

Strategist 5, 2026-12-20, from the Journal (pp.9, 14-19), the Rule Book (pp.1-9) and the Cluebook's "Monsters: how to
deal with them" (pp.54-59); *seen* where a Player saw it. The fight plans' section 0 carries the short form.

**The five draconians** (all made from good dragons' eggs; **all resist magic: any spell may fail on any one**, *book*;
*seen*: Magic Missile did nothing to a baaz, Sleep missed one baaz twice, then took most):

| Kind (egg) | In life | On death | What the party does |
|---|---|---|---|
| **Baaz** (brass) | the weakest; fast; a sword, 1-8 | turns to stone and crumbles; **the weapon that killed it may stick and be pulled from the hand** (*seen* C4: "AXEL GREASE LOSES HIS WEAPON"); returned after a **won** fight, **unreadied**; **lost if the party flees** | every fighter carries a second melee weapon; mid-fight, ready the spare at once (VIEW, READY); **after every baaz fight, re-ready every weapon** (the returned one is not readied). Sleep and Stinking Cloud work (*seen*) |
| **Kapak** (copper) | licks its weapon: **each hit, save or be paralysed**; a paralysed member is knocked out by the next blow aimed at him | **dissolves into a pool of acid: 1-6 each time a member steps in** | Bless (and Prayer) **before** the fight (saves); kill them at range or put them out (Sleep, Stinking Cloud); stand a fighter beside a paralysed member; walk round the pools |
| **Bozak** (bronze) | **a caster: Lightning Bolt first, then Slow, Magic Missile**; also claws and weapons | **explodes: 1-6 to everyone adjacent**; a knot of them can chain-explode | a round-1 target like any caster: Magic Missile or an arrow stops its spell (a hurt caster can't cast that round); **kill it with spells or missiles; never melee a dying bozak with a member under 7 HP**; a Fireball into a knot sets off the chain |
| **Sivak** (silver) | **the strongest fighter: three attacks a round, a good THAC0; flies; a shapeshifter** (the first outpost's commandant and Jelek's Sir Lebaum are sivaks in disguise) | nothing special | never leave a mage or a hurt member where a sivak reaches; gang up on one at a time; Stinking Cloud and the area spells (the Cluebook doesn't list Sleep or Hold for any draconian but baaz and kapak's Sleep); the best AC in front |
| **Aurak** (gold) | **energy bolts, poison gas, claws; Fire Shield; mind control on characters of level 7 and below** (all of ours in Champions) | **killed once, it rises angry at 20 HP; killed again it becomes a ball of lightning that attacks for several rounds, then explodes: heavy damage and a stun to everyone adjacent** | **the first target of any fight it's in**; Magic Missile can stop its spell; Dispel Magic strips its Fire Shield; spread out (the gas); **after its second death, put one empty square between it and every member** (the free back-attack for walking away costs less than the blast) |

**Other Krynn rules that act differently from the Realms:**

- **The moons** (section 2): the White Robes' spell count, saves and level move with Solinari (36 days, 9 a phase);
  bonus spells lapse at the phase's end. Low sanction: saves -1. Fight set fights at waxing or full.
- **Robes and spheres:** White Robes can't learn Knock, Haste, Enlarge, Invisibility, Mirror Image, Strength, Slow,
  Dimension Door or Fear; a mage uses **only scrolls of his own robe** (Red scrolls at Throtl 14, the Southern Outpost,
  Huerzyd and Gargath Keep are useless to us: sell); Read Magic first. A spell learned before the order (our Enlarge)
  stays.
- **The gods** (Journal p.16): each god gives powers and SPECIAL spells (section 1). Majere: TURN as a cleric two
  levels higher. Mishakal: +1 die on every healing spell (BAND AIDA heals best: let her cast the cures). Clerics need
  no book: every spell of their level is on the list. **Knights can never use cleric scrolls.**
- **The knights:** the tithe at every outpost entry (Crown 10% of his own money; Sword and Rose all but 20 steel):
  **keep money off SIR LOIN**; XP for knightly deeds; the orders (section 1); some adventures can only be finished with
  a knight in the party (Journal p.10): never drop him. Vaults belong to the orders (100-steel lots, 20 fee, any outpost).
- **Dragons:** the larger cause **dragon fear** (a THAC0 penalty; the Journal: some panic and flee): **Bless and Prayer
  before every dragon fight**. White: cold breath, hard to hit: Resist Cold on all, the Wand of Ice Storm, Magic
  Missile. Black: acid: spread out, Stinking Cloud and melee. Blue (old, few): lightning that **rebounds off a wall
  and can hit twice**: nobody with his back to a wall in its line. Green: poison gas over a wide area, 56 damage, only
  a save halves it: kill it first with everything. Red: young ones are melee work; the huge old reds in Kernen want
  Resist Fire and the **Scroll of Protection vs. Dragon Breath (Jelek 14)**.
- **Undead:** immune to Sleep, Charm, Hold Person and Stinking Cloud. **Turned undead give no XP** (destroyed by a turn
  they do) and leave the field (*seen*: they vanish; with only turned undead or a charmed foe left, the game asks
  CONTINUE BATTLE: NO wins). Turning (Majere = two levels higher; levels for BOO BEGONE in brackets): skeletons sure at
  4 (2), zombies alike, ghouls sure at 5 (3), ghasts likely from 5 (3) and sure at 8 (6), skeletal knights only a lucky
  roll from 6, the death knight never. **Ghouls paralyse but not elves; ghasts paralyse elves too** (and their stench
  lowers our fighting): Bless and Prayer. **Swords and arrows do half to skeletons and skeletal knights** (maces and
  flails full). **Spectral minions:** magic weapons only, can't be turned; met only if the Tomb's test (Sir Dargaard)
  is failed. **The death knight** (Sir Lebaum): a massive Fireball first, then gates in ghasts; fear in melee range; hard
  to hit; **turns non-area spells back on the caster 11% of the time**; can kill outright: Resist Fire on all, Prayer,
  Bless; then blows.
- **Things that take or spoil gear:** the baaz's weapon (above); **cursed berserker weapons** (the Two-Handed Sword at
  Gargath Keep 13 and the long sword in the Tomb, 20): never ready them (Remove Curse, Mishakal's SPECIAL, to drop one);
  the Hoopak +2 is kender-only (sell). The Cluebook: a **charmed foe's gear is not loot** after the fight (*seen*
  otherwise once: A5's charmed curate's gear and the key were in the pile; record it each time).
- **Things that act on death:** baaz (the weapon), kapak (acid), bozak (explosion), aurak (rises, then the ball and the
  blast). **Our** dying: 0 HP unconscious; -1 to -9 bleeding 1 a turn until bandaged (DONE → BANDAGE); -10 dead. **Elves
  can't be raised.** An unconscious member can't memorize and doesn't heal by REST: a camp cure raises him (*seen*).
- **Poison kills outright** (giant snakes, spiders, centipedes): Neutralize Poison (the two A9 scrolls) or a temple;
  **never Slow Poison** away from a temple (it only delays death). The Periapt (F14) on the front fighter.
- **Combat rules seen:** a member hit before his turn loses CAST that round, and a caster hit while casting loses the
  spell: **hurt every enemy caster every round, even for 1 point**, and guard ours. **ABORT SPELL at the aim loses the
  spell** (*seen*). DELAY is under DONE (DONE: GUARD DELAY QUIT BANDAGE AUTO SPEED), not on the top menu (*seen*). A
  spell can be cast after a move (MOVE, DONE ends the move; CAST stays, *seen*). Missiles can't fire with a foe adjacent;
  thrown weapons and hoopaks can. Bows shoot twice a round, darts three times. Fighters and knights from level 7 attack
  twice every other round. **Fleeing:** if all the active members flee, the unconscious and dead are lost and the fight's
  XP too.
- **Sleep in Krynn** (*seen*): a 3x3 took 8 at once (F3 warriors and hobgoblins); TARGET reaches 8 squares across
  from the caster. **The enemy's Hold Person is this stretch's killer:** C3 clerics cast it in round 1 (A16, B5 tries
  1-3, B11, a catacombs patrol lost): PfE on all six before a set fight; their clerics before anything else.
- **Training** (*seen*): one level a visit; XP over the next level is cut to one short of it; a mage picks his new
  spell at once and **the cursor starts on the last row** (check the name before LEARN). REST shows 0:00 until the
  spent spells are picked again.
- **The copy-protection prompt** comes at the start and at some SAVEs: the Player answers from `.lab` (section 1).

## 3. The magic items, where they're won (for the gear check; *book*, Cluebook p.60)

| Where | What |
|---|---|
| A9 | Shield +1, Potion of Healing, 2 cleric scrolls of Neutralize Poison |
| A14 / A15 | a Red / **a White** mage scroll (3 spells each) |
| B5 | Flail +1, Potion of Extra Healing |
| B9 | **Potion of Speed**, 10 Arrows +1 |
| C6 | **Wand of Ice Storm**, Bracers AC6, Hoopak +2 (kender only), Potion of Invisibility |
| C9 / C11 | Chain +1 / **Ring of Protection +1**, Potion of Healing |
| D7 | Plate +1, **Gauntlets of Ogre Power** |
| E10 | a White and a Red scroll |
| E13 | **Longsword +1/+4 vs. reptiles** (leave the two-handed sword: cursed) |
| F14 | **Scroll of Protection vs. Dragon Breath** (keep for S6), **Wand of Fireballs**, **Periapt of Proof vs. Poison** |
| G8 / G20 | Longsword +2, **Girdle of Giant Strength**, 6 Solamnic Plate (knights) / Longsword +5 (given up at G22) |
| I13 / I21 | **Mace of Disruption** / a White and a Red scroll, Potion of Extra Healing |
| K21 | Longsword +2, Shield +1, 2 random items |
| L14 / L19 | a random item / **Bracers AC4, Necklace of Missiles** |
| M3, M9, M11, M13, M17 | a White and a Red scroll; 2, 2, 2 and 3 random items |
| O7 | **the Dragonlance, Ring of Protection +2, Cloak of Displacement** |
| O11 / O17 | Plate +1, Shield +2, Longsword +3, Mace +2 / Wand of Lightning, Wand of Paralysis, Two-Handed Sword +3 |
| Q10 / S3 / S8 | 2 random items / Gauntlets of Ogre Power, Two-Handed Sword +2 / Plate +1, Longsword +1, Shield +1 |

Who gets what (a first cut; the Player adjusts by the identified items): SIR LOIN the Solamnic Plate, the Longsword
+1/+4 vs. reptiles (then the Dragonlance); AXEL GREASE the Gauntlets, Plate +1, the best long sword; the clerics the
Flail +1, the Mace of Disruption, the shields; the mages the Bracers and the Rings; the Periapt on the front fighter.
Charged items (the wands, the Necklace) for fights the spells can't win (card 11): C20 and the dragons.

## 4. What this party lacks, by the books (for the Lead; not on the Player's door)

1. **Knock** (Red Robes only, *book* Journal p.54). Two doors are wizard-locked: L19 (the thieves' treasure: "the
   strongest fighters" can open it) and **O7, the Dragonlance's room ("use a Knock spell")**. SIR LOIN has 18/00;
   AXEL GREASE 18/00 too. **Open until the door:** whether a fighter can force O7. The Dragonlance is the Cluebook's
   tool for O15 and S6; without it those two fights get harder, not impossible (S6's other way: Resist Fire, one
   dragon at a time).
2. **Haste** (Red only): the Cluebook recommends it at H15, I13, K21-22, O17, S5-S6. Ours: the Potion of Speed (B9),
   Prayer and Bless; card 13 keeps Haste for when stuck anyway.
3. **No kender:** no YELL taunt; the Throtl kender is with the party only until A13.
4. **No thief:** a few trap XP lost (A17, A21, A22, M9); nothing on the main path.
