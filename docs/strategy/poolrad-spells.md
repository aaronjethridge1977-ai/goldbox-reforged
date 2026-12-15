# Pool of Radiance: the spell primer

For the Player: what to cast before a fight, what is short, what lasts, and what works only on members no foe is
touching. One page to read at every loadout review and every fight's door. Drafted by the Curse guide (2026-12-12),
reviewed by the Lead and Jeremy the same day, from the Manual's spell list (pp.23-27, `.lab/books`), Pool's own spell table (START.EXE, read
with the layout in `scripts/formats/spell_table.gd`), our engine's spell code (`scripts/combat/combat_spells.gd`,
whose notes cite GAME.OVR and DOSBox checks) and the lines already in `docs/playbook.md` and `poolrad.md`. Tags as in
the playbook: *book*, *code*, *seen*. Where the book and the code disagree, the code wins: the Player plays the
original.

**Units.** A round is one minute; a step is one minute (ten with SEARCH on); a rest's steps are five or ten minutes.
"Level" is the caster's level. Pool's caps: cleric 6, magic-user 6. A scroll's spell goes off at level 6 whoever reads
it; a potion's at 12. *code* (START.EXE spell table bytes 4-5; game clock; poolrad.md section 4)

## The card (read it at every loadout review and every fight's door)

**The rules** (section 1 has the sources)
1. **Cleric spells and magic-user 3rd-level spells go off later in the round; a hit on the caster first loses them.**
   Cast them from a square no foe can reach this round. Magic-user 1st- and 2nd-level spells go off at once.
2. **Bless cast in a fight skips every member a foe is touching.** Bless before the lines meet, or on the doorstep.
3. **Prayer sits on the caster:** it reaches everyone within 6 squares in his sight, and **reaches no one while he's
   down** (the effect stays on him, but a fallen figure has no size on the field). Keep him standing.
4. **Touch spells (Cure Light Wounds among them) need the caster beside the target.**
5. **No ally inside an area spell, ever:** Sleep 3x3, Stinking Cloud 2x2 from the aim, Fireball radius 3, Lightning
   Bolt's bouncing line.
6. **A foe hurt before his turn can't cast that round** (the same rule as ours in rule 1). Against a crowd of
   casters, **spread the damage:** one hit or one missile per caster, area spells on the groups, Magic Missile on the
   untouched, rather than killing them one at a time. Hitting a caster after BEGINS CASTING is usually too late.
   *seen* + *code* in Silver Blades (Player 161, the Dreadlord; the Lead 2026-12-12 15:11). Holds in all four games for monsters and party alike; a hit after BEGINS CASTING loses the spell and wipes it from memory (*code*, lookups.md 2026-12-12 15:24).

**Jeremy's standing rules** (2026-12-13, through the Lead; doctrine P6, P9, X6 and section S)
- **Every spell a set fight needs is available at its start** (2026-12-15): spend freely before it (every caster's
  attack spells from round 1, no casters on GUARD) when a rest and memorizing fit in between; hoard only what it
  needs and can't be got back.
- **Before every set fight, every caster's whole spell list against the foe sheet**, not the last fight's loadout, and
  **one strategy chosen from the sheet** (doctrine section S: S1 "wall and burn" for many melee foes plus casters with
  little magic resistance; S2-S7 on trial).
- **Fail fast:** a try stops at the first death; up to 5 round-1 restarts a set fight, each with a new seed.
- **Haste only when absolutely necessary:** Pool's Haste ages its targets (doctrine P7; poolrad.md section 4).

**The check** (section 8; section 9 for the foes)
1. **Every spell slot filled?** Empty slots lose fights (Silver Blades, 2026-12-12: 18 empty).
2. **What do the casters know but haven't memorized?** Read each book and scroll against the fight ahead.
3. **Which spell beats each foe here, and which fail?** Section 9.2; a foe not listed, section 9.1's tests. **And a foe sheet from the monster records before every set fight:** sees invisible, immunities (hold,
   fire, cold, lightning), magic resistance, save vs spell, HP, their spells (the Dreadlord's would have saved two
   tries: all three kinds see invisible; he can't be held, burned, frozen or shocked; the Lead 2026-12-12).
4. **Long buffs in camp, short ones held for the pivotal round** (sections 2 and 3).
5. **Will the buffs still be up at round 1?** Count the clock from the casting to the trigger: a step is 1 minute, 10
   with SEARCH on (Silver Blades: 15 steps with SEARCH on to the Golden Warrior and every buff had run out). **SEARCH
   off for the last approach; cast on the doorstep.**
6. **Who casts the delayed spells, from which square** (rule 1); **who carries the cures and how they reach** (rule 4);
   **where each area spell lands** (rule 5).
7. Scrolls, wands, potions and the Necklace: whose, and which round.
8. **After two losses:** name each counter in section 9.2 not yet tried before calling the fight stuck.

---

## 1. The five rules

1. **Cleric spells and magic-user 3rd-level spells go off later in the round.** CAST says BEGINS CASTING and the turn
   ends; the caster's initiative drops by the spell's delay ÷ 3 (Bless and Cure Light Wounds' delays put them well
   back), and the spell is aimed and goes off at that later turn. **A hit on the caster before then loses it.** Cast them from a square no
   foe can reach this round. Magic-user 1st- and 2nd-level spells (and Detect Magic, Slow Poison, Blink) go off at once.
   *code* (START.EXE byte 12, the casting delay; GAME.OVR 0x14C0F; combat.gd `delay_cast`) + *seen* (doctrine M1)
2. **Bless reaches only members no enemy is touching.** Cast in a fight, it skips every ally adjacent to a foe: bless
   before the lines meet, or in camp on the square before the trigger. *code* (combat_spells.gd: "the caster's side,
   not those next to an enemy") + *book*
3. **Prayer lives on the caster.** It goes on the caster only; every figure within 6 squares with a clear line to him
   gets its effect (ours +1, theirs -1). **It stays on him when he falls but reaches no one while he is down:** Prayer
   isn't among the effects removed at 0 HP, but a fallen figure is taken off the battle map (its size set to 0), and
   the aura's range walk starts from his square, so it finds none. Back on his feet in the same fight, his Prayer
   reaches again. Keep the praying cleric standing, behind the line, in sight of the fighters. *code* + *seen* (the
   aura: combat_spells.gd `prayer()`, GAME.OVR 0x2B04A; the fall: Pool rebuild v1.3 and Curse's PutOutOfPlayWithStatus;
   seen in Curse: check 801, a fallen ALWYN's Prayer gave NESSA nothing at draw 4184 in the original's trace, Combat
   Chat 153; Combat 154)
4. **Touch spells need the caster beside the target:** Cure Light Wounds, Cause Light Wounds, Shocking Grasp, Burning
   Hands, Cause Blindness, Cause Disease, Bestow Curse. The attacks among them roll to hit like a blow (the fight's own
   to-hit penalty included). *code* (range 255 = touch; GAME.OVR 0x279AD, 0x2BBA1) + *seen* (poolrad.md section 4)
5. **No ally inside an area spell, ever.** Sleep (3x3 round the aim), Stinking Cloud (the aim square, right, below,
   below-right), Fireball (every square within dx²+dy² ≤ 10 of the aim), Lightning Bolt (a line that bounces off walls,
   8 squares' worth, the caster too). *code* + *seen* (doctrine M6)

## 2. Before the fight (cast in camp on the square before the trigger)

Long enough to carry into the fight. Spells cast in camp keep running into the next fight. *seen* (playbook section 3)

| Spell | Class, level | Lasts | At level 1 / 6 | Notes |
|---|---|---|---|---|
| Strength | MU 2 | 60 min a level (camp only) | –; 3-6 hours | strength by the target's class *book* |
| Enlarge | MU 1 | 10 min a level | 10 / 60 min | ogre or giant strength for the fight; nothing on 18/00 *seen* |
| Resist Fire / Resist Cold | C 2 / C 1 | 10 min a level | 10 / 60 min | before fire giants, breath, enemy Fireballs |
| Protection from Normal Missiles | MU 3 | 10 min a level | – / 60 min | archer-heavy fights |
| Shield | MU 1 (self) | 5 min a level | 5 / 30 min | better AC and saves; stops Magic Missile |
| Protection from Evil | C 1 / MU 1 | 3 / 2 min a level | 3 / 18 min (C) | +2 AC and saves against evil attackers; touch |
| Protection from Evil 10' | MU 3 | 2 min a level | – / 12 min | everyone beside the target, while they stay beside him *book* |
| Mirror Image | MU 2 (self) | 2 min a level | – / 12 min | d4 images; **in Pool they take only spells, not blows** (original's bug #14) *code* + *seen* |
| Invisibility 10' | MU 3 | until the member attacks | | castable in camp; the party goes in invisible *seen* |
| Haste | MU 3 | 3 + 1 min a level | – / 9 min | see section 3; in camp it reaches the first members in party order, as many as the caster's level *seen* |

**Short buffs cast in camp waste most of their time:** Bless (6 minutes) and Prayer (1 minute a level) cast in camp
last into the fight only if the fight starts within a step or two: cast them last, on the trigger's doorstep. A Bless
or Prayer cast in a fight's last rounds carries into a fight one or two steps later. *seen* (playbook)

**A memorized spell can't be swapped in camp:** plan the slots for the door's buffs at the last safe rest. *seen*
(Player 94)

## 3. At the pivotal moment (short: cast in the fight)

| Spell | Lasts | When |
|---|---|---|
| Bless (C 1) | 6 rounds | the round before the lines meet (rule 2) |
| Prayer (C 3) | 1 round a level | the round the hard foes close; keep the caster standing (rule 3) |
| Haste (MU 3) | 3 + 1 rounds a level | the boss round; up to the caster's level of figures; double moves and blows, not spells; **each target ages a year** (Pool): bosses and fights already lost without it only (P7) *code* + *Jeremy* |
| Spiritual Hammer (C 2) | 1 round a level | a cleric's magic weapon for foes plain weapons can't hurt; it strikes at range *book* |
| Slow (MU 3) | 3 + 1 rounds a level | up to the caster's level of foes: half moves and blows; cancels their Haste *code* |
| Blink (MU 3, self) | 1 round a level | a mage the foes keep reaching *book* |

## 4. Disablers (the fight-winners)

| Spell | Takes | Save | Lasts | Rules |
|---|---|---|---|---|
| Sleep (MU 1) | 3x3 round the aim, 4d4 hit dice' worth, weakest first | none | 5 rounds a level | costs 1 HD for 1 HD, 2 for 2, 4 for 3, 6 for 4; nothing of 5+; never undead; the caster too if inside: aim 2+ squares off *code* + *seen* |
| Hold Person (C 2 / MU 3) | 1-3 (C) / 1-4 (MU) persons | yes: -2 (C) / -3 (MU) on one target, -1 on two | 4 + 1 (C) / 2 (MU) rounds a level | humans and humanoids of one square only: no undead, trolls, beasts, large; **aim at one dangerous foe for the best odds** *code* |
| Stinking Cloud (MU 2) | the 2x2 from the aim, range 3 | vs poison | the cloud 1 round a level; a failed save helpless d4+1 rounds | anything that breathes (ghouls too); our own beside the aim choke too *code* + *seen* |
| Charm Person (MU 1) | one humanoid | yes | until it breaks | nothing large; a charmed **member** stays charmed after the fight (Dispel Magic in camp) *code* + *seen* |
| Silence 15' (C 2) | one figure only | rolled, doesn't stop it | 2 rounds a level | stops a caster; spreading out doesn't help against it *code* + *seen* |
| Ray of Enfeeblement (MU 2) | one | yes | 1 round a level | cuts a brute's damage *book* |
| Snake Charm (C 2) | snakes up to the cleric's HP | none | 5-8 rounds | snakes only *book* |

Helpless foes (asleep, held, choking) die to any one blow. *code* (doctrine M7)

## 5. Damage

| Spell | Damage | Notes |
|---|---|---|
| Magic Missile (MU 1) | **the original: (level ÷ 2)d4 + level ÷ 2, all on one target** | level 1: nothing at all; 2-3: d4+1; 4-5: 2d4+2; 6: 3d4+3; no save; goes off at once; Shield stops it *code* (original's bug #1; ours with the bugs off: (level+1)÷2 missiles) |
| Fireball (MU 3) | level d6, save for half | radius 3 (dx²+dy² ≤ 10); the book's indoor/outdoor sizes are not the code's; burns trolls down for good *code* |
| Lightning Bolt (MU 3) | level d6, one roll for everyone it hits, save for half *code* + *seen* (Combat Chat 36's lb1; Combat 154) | 8 squares' worth from the aim, bouncing off walls; anyone on the path, the caster too *code* + *seen* |
| Burning Hands (MU 1) | the caster's level, no save | touch *code* |
| Shocking Grasp (MU 1) | 1d8 + level | touch, rolls to hit *code* |
| Cause Light Wounds (C 1) | 1d8 | touch, rolls to hit *code* |

## 6. Healing and the rest

- **Cure Light Wounds (C 1): 1d8, touch, goes off later.** In a fight the cleric must stand beside the wounded and not be
  hit first. *code* + *book*
- **Slow Poison (C 2):** at once; the poisoned stands at 1 HP for an hour a level, then dies unless a temple's
  Neutralize Poison or a cure comes in time. Keep one memorized. *seen* + *code*
- **Cure Disease (C 3, camp only):** cures mummy rot; cast before resting (the diseased heal nothing). *seen*
- **Dispel Magic (C 3 / MU 3):** ends effects in the area (ours and theirs); **the original dispels only the first
  figure** (bug #15); in camp, on one member, it ends a charm. *code* + *seen*
- **Remove Curse (C 3):** lets a cursed item go. **Animate Dead (C 3):** the dead in the area rise on our side. *book* + *code*
- **Camp only:** Read Magic (its scroll effect lasts a minute: read and USE the scroll in the same camp), Friends (2d4
  Charisma, at most 25, a minute a level: just before a talk), Find Traps, Knock, Strength, Cure Disease. Chosen in a
  fight: CAMP ONLY SPELL and the turn is kept. *seen*
- Rarely worth a slot: Curse, Cause Blindness, Cause Disease, Bestow Curse, Protection from Good, Reduce, Detect
  Invisibility, Detect Magic (outside the audit). *Jeremy* (playbook section 3)

## 7. Where the Manual is wrong for the original

| Spell | The Manual | The code |
|---|---|---|
| Magic Missile | one missile every two levels, 2-5 each | (level ÷ 2)d4 + level ÷ 2: nothing at level 1 |
| Mirror Image | images take attacks | images take only spells |
| Curse | enemies not in melee | every enemy in the area (no adjacency test) |
| Fireball | 2-square radius outdoors, 5 indoors | radius 3 by dx²+dy² ≤ 10 |
| Stinking Cloud | helpless 2-5 turns | helpless d4+1 rounds |
| Slow | lasts 5 + 1 rounds a level; a save | the table: 3 + 1 rounds a level; **no save**: the spell code rolls a save only for a spell whose table entry has one, and Slow's has none; only a resistance can stop it (an elf's or half-elf's d100, a monster's magic resistance, as for any effect) *code* (ours and the v1.3 rebuild agree, Combat 154; not yet filmed) |
| Dispel Magic | every spell in the area | the first figure only |

## 8. Before every hard fight: the spell check

0. Is every spell slot at every level filled, and what do the casters know (books, scrolls) but haven't memorized?
   *Jeremy* + *seen* (Silver Blades 2026-12-12: 18 empty slots; Mass Invisibility, Silence and Disintegrate known, not
   memorized)
1. Which disabler fits these foes (section 4: persons → Hold; masses under 5 HD → Sleep; breathers → Stinking Cloud;
   a caster → Silence or Hold)? Is it memorized, in enough copies?
2. Which long buffs go on in camp (section 2), and which short ones are saved for the pivotal round (section 3)?
3. Who casts the delayed spells, and from which square no foe can reach (rule 1)?
4. Who carries the cures, and how do they reach the wounded (rule 4)?
5. Where will each area spell land with none of ours inside (rule 5)?
6. Scrolls, wands, potions and the Necklace: whose, and which round (playbook section 4).
7. Will the buffs still be up at round 1? Count the game clock from the casting to the trigger (a step 1 minute, 10
   with SEARCH on). Turn SEARCH off for the last approach and cast on the doorstep. *seen* (Silver Blades
   2026-12-12: 15 steps with SEARCH on to the Golden Warrior, every buff gone before round 1)

After two losses, answer this list again before calling the fight stuck: name each spell that fits these foes and
hasn't been tried.

## 9. By foe: what to cast, and what fails

The other half of the primer: look up the foes in front of you, not the spells. Every line is from Pool's own monster
files (MONnCHA.DAX: creature type at record 0x9F, size at 0x6C, hit dice at 0x73; MONnSPC.DAX: each monster's
special powers and immunities, decoded in `scripts/combat/special_affects.gd`) and the spell code that tests them
(`combat_spells.gd`). Ids are the doctrine's enemy types (doctrine.md layer 2; poolrad.md section 4 has Pool's lines).

### 9.1 The tests the spells make (so any foe can be read)

| Spell | Works only when the foe... | Foe record |
|---|---|---|
| Hold Person | is a person or humanoid (type 0 or 1) **and one square** (size 1), and has no hold immunity | type ≤ 1, size ≤ 1; not 0x6D, 0x6F, 0x7D |
| Charm Person | is a person or humanoid, not large | type ≤ 1, size ≤ 1; not 0x6C, 0x7D |
| Sleep | has 4 hit dice or fewer (a 5-HD foe costs 10 of the 4d4) and no sleep immunity | HD ≤ 4; not 0x6C, 0x7D (elves 90%) |
| Stinking Cloud | can be poisoned (most can) | not 0x6F, 0x7D (always save against poison) |
| Fireball, Burning Hands | isn't fire-proof | 0x70 none; 0x71 (efreeti) one less a die; 0x5D half |
| Magic Missile, Lightning Bolt | isn't the juju zombie | 0x5B ignores both; 0x72 halves lightning |
| Plain weapons | isn't magic-only | 0x77 magic only; 0x60 magic or silver; 0x7B silver half; 0x74 magic half |

So: **Hold Person fails on gnolls (size 2), bugbears, ogres and every beast, giant and undead**; the ogre leader (size 1,
type 0) can be held. **Stinking Cloud fails on every undead but the ghoul.** **Sleep fails on every undead.**

### 9.2 Pool's foes

| Foe (Pool's names) | Use | Don't | Why |
|---|---|---|---|
| **E1 Weak masses:** kobolds, goblins, orcs, hobgoblins, guards, bandits, buccaneers, nomads | Sleep on the thickest clump (all under 3 HD); Stinking Cloud; Fireball on a big bunch; Hold Person on the leaders | spells on the rank and file a fighter can sweep | doctrine M4: a fighter gets one blow a level on sub-1-HD foes |
| Gnolls, bugbears | Sleep (2 and 4 HD); Stinking Cloud | Hold Person, Charm (size over 1) | *code* |
| Ogres | Stinking Cloud; Ray of Enfeeblement; Fireball | Hold, Charm (size 130); Sleep (5 HD: rarely) | *code* |
| Ogre leader | Hold Person (size 1); Stinking Cloud | Sleep (7 HD) | *code* |
| **E2 Trolls** | **Fireball and fire: a troll downed by fire or acid stays down**; Stinking Cloud; downed by weapons, **stand a member on its square** or it rises at full HP in 3d6 rounds | Hold (type 10), Sleep (7 HD), Charm | *code* (0x64, 0x65) + *book* + *seen* |
| **Giants:** hill, fire | Stinking Cloud; Ray of Enfeeblement; Resist Fire on the party against fire giants; Prayer and Bless for the fighters | **Fireball on fire giants (immune)**; Hold, Charm, Sleep; missiles thrown from range are dodged half the time (boulders) | *code* (0x70, 0x78) |
| **E3 Undead:** skeletons, zombies, juju zombie, wights, wraiths, spectres, mummies, vampires | **TURN in round 1**; Fireball (the mummies: TURN, two Fireballs); Protection from Evil on the front (+2 AC and saves against evil); magic weapons | **Sleep, Hold, Charm and Stinking Cloud** (all immune); cold (immune); **plain weapons on wights (magic or silver), wraiths, spectres, mummies, vampires, juju zombie (magic only)** | *code* (0x6C, 0x6D, 0x6F, 0x7D, 0x6E, 0x77, 0x60, 0x7B) + *Jeremy* |
| Juju zombie | Fireball (half); magic weapons; TURN | **Magic Missile and Lightning Bolt do nothing**; arrows half | *code* (0x5B, 0x5E, 0x5D) |
| Ghouls | **Stinking Cloud works** (aim two squares off); TURN; elves can't be paralysed | Sleep, Hold, Charm; stepping a non-elf away from two or more (free swings, then the held die) | *code* (0x6C, 0x44) + *seen* |
| Mummies | Bless, Prayer before the door (their fear at the fight's start: a save or held 1d4 rounds); TURN; Fireball; a flask of oil does 3d8 | Sleep, Hold, Stinking Cloud; magic weapons do half | *code* (0x52, 0x74, 0x7A) |
| Vampires | Protection from Evil (their charm gaze saves at -2); a readied Mirror or Wooden Holy Symbol keeps one off its bearer; magic weapons; finish it fast (it regenerates, and escapes as gas) | Sleep, Hold, Stinking Cloud; Lightning Bolt (half) | *code* (0x54, 0x7E, 0x62, 0x67, 0x72) |
| Drainers (wights, wraiths, spectres, vampires) | Restoration scrolls in hand; TURN (spectres need cleric 5) | | *code* (0x55, 0x56) |
| **E4 Enemy casters:** magic-users (the LEVEL n MUs, Yarash, Diane, Genheeris, Al-Hyam Dazid, the evoker, theurgist, shaman), clerics (Grishnak, Dirten, acolytes, curates) | **Hit them before their spell goes off: a hit loses it** (Magic Missile goes off at once; arrows; a fighter's blow); **Silence on the caster** (one figure, his save doesn't stop it); **Hold Person on him alone** (-2 or -3 to his save); Sleep the low ones (evoker 2 HD, theurgist 4, LEVEL 3 MU); Stinking Cloud; Shield on our mage against their Magic Missiles | Mirror Image against their blows (it takes only spells) | *code* + *seen* (Grishnak's Silence, Yarash) |
| **E5 Beasts:** displacer beasts, tigers, wolves, boars, hippogriffs, centaurs, minotaurs, giant mantis, ankhegs, wyverns | Stinking Cloud; Sleep on the small ones (wolves 3 HD, boars, hippogriffs, centaurs 4); Fireball on a pack; Ray of Enfeeblement on the big | Hold, Charm (beasts and large) | *code* |
| Wild boar | kill a downed boar before its timer: it fights on | | *code* (0x63) |
| Giant mantis | members with Strength 19+ can't be held fast; Enlarge or Strength first | | *code* (0x4D) |
| Ankheg | spread out: it spits acid once (8d4, save half) | | *code* (0x79) |
| **E7 Poisoners:** scorpions, giant snakes, frogs, wyverns, phase spiders | Slow Poison memorized (and a temple's Neutralize in reach); Stinking Cloud; Sleep the scorpions (3 and 5 HD) | Hold, Charm | *code* (0x40-0x46) |
| **Petrifiers:** basilisk, medusa | a **readied Mirror reflects the gaze**; Stinking Cloud (the basilisk died helpless) | Hold, Charm, Sleep (7 HD basilisk) | *code* (0x53, 0x7F) + *seen* |
| **E11 Paralysers:** thri-kreen, driders | Stinking Cloud; fight them disabled; thri-kreen dodge 60% of missiles | Hold, Charm; Sleep (7 HD) | *code* (0x43, 0x45, 0x68) |
| Stirges | kill the latched ones first | | *code* (0x4C) |
| Efreeti | Stinking Cloud; Resist Fire | Fireball (one less a die); Hold, Charm, Sleep | *code* (0x71) |
| **E10 Phase spiders** | GUARD and strike as they come | | *book* |
| Tyranthraxus | Bless, Prayer and Protection from Evil before him (his fear holds levels 0-3 for good, weakens 4-5); Haste and Enlarge on the fighters; spread out and off his lightning's line (it does his HP) | relying on spells (15% fail on him); the first attack roll against him each fight misses | *code* (0x51, 0x58, 0x59, 0x6A) |

### 9.3 Using this at a fight

1. **Before the door:** list the fight's foes (the strategy file's set battle, or the area's bands), look each up in
   9.2, and memorize the "Use" column's spells; put the long buffs on in camp (section 2).
2. **Round 1:** the fight's most dangerous foe by 9.2 (casters first, then paralysers, drainers, trolls) gets its
   counter; never spend a turn on a spell from its "Don't" column: the game answers IS UNAFFECTED and the turn is gone.
3. **After two losses:** go down 9.2's "Use" column for each foe in the fight and name the ones not yet tried.

A foe not listed: read its record with 9.1's tests (type, size, hit dice, immunities) before choosing a spell.
