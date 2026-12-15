# Secret of the Silver Blades: the spell primer

For the Player: what to cast before a fight, what is short, what lasts, what works only on members no foe is touching,
and what beats each foe. Built as Pool's (`poolrad-spells.md`, the model the Lead and Jeremy approved 2026-12-12) by the
Curse guide, 2026-12-12, from the Journal's spell chapter (printed pp.21-26, `.lab/books`), Silver Blades' own spell
table (START.EXE, the names at 0x112CE in 35-byte entries and the 16-byte table after them, read with
`scripts/formats/spell_table.gd`'s layout), the code findings already in `silver-blades.md` and `silver-blades-plan.md`
(section 4, from Talonius' Silver Blades rebuild, read only) and what the Player has seen. Where the book and the code
disagree, the code wins; where the code isn't read yet, the line says **open**.

**Units.** A round is one minute; a step one minute (ten with SEARCH on). "Level" is the caster's level. Slots,
learning and memorizing: `silver-blades-plan.md` section 4.

## The card (read it at every loadout review and every fight's door)

**The rules** (section 1 has the sources)
1. **Most spells go off later in the round, and a hit on the caster first loses them.** Cleric spells, magic-user
   spells of 3rd level and up, and the druid's: BEGINS CASTING, then the aim later in the round. **A member hit before
   his turn gets no CAST at all that round.** Cast from the back row, early. At once: magic-user 1st and 2nd level,
   Dimension Door, Globe of Invulnerability, Delayed Blast Fireball, Power Word Stun, and the cleric's Heal.
2. **Bless, and Mass Invisibility cast in a fight, skip every member a foe is touching.** Bless before the lines
   meet. Mass Invisibility cast on the doorstep covers everyone, with no time limit.
3. **Prayer and Silence are auras on their carrier.** Prayer sits on the caster: everyone within 6 squares of him gets
   it. **Silence silences everyone of either side within 1 square of its carrier, the neighbours with no save; but a
   made save cancels it on the carrier, and with it the aura.** So aim it at a foe caster standing beside other
   casters: if he fails, he and his neighbours are silenced. Not on our own fighter (he saves it off; Curse is the
   game where that works); never in camp. **The best carrier is often not a caster** (Jeremy, 2026-12-12; checked,
   lookups.md 11:35: save vs spell, no modifier; the Banite priests save at 11, half the time; storm giants 7): only the target saves, so pick the foe beside their casters who is likeliest to fail (a guard,
   a minion, a low-level caster: magic-users save best against spells, then clerics, then fighters and low-HD
   monsters; magic resistance counts on him alone) and least likely to walk away (the aura moves with him: a held
   foe, a guard on his post or another caster beats a fighter about to charge, who may carry it onto our clerics).
   Prayer's -1 helps the roll. In the Dreadlord's fight, a priest touching other priests was the best target. A fallen caster's Prayer
   reaches no one (Combat 152-153): keep him standing.
4. **The globes stop our spells too.** A Minor Globe (levels 1-3) or Globe of Invulnerability (1-4) cancels friendly
   buffs on its member: **buff first, globe last.** Ice Storm passes a Minor Globe; Delayed Blast Fireball passes both.
5. **No ally inside an area spell:** Fireball radius 3, Ice Storm radius 2, Cloudkill 3x3 (members of 7 HD and more
   stand in it unharmed), Lightning Bolt's line (it bounces back off walls, the caster too). **Death Spell may kill
   our own of 8 HD or less inside it** (**open**: the Journal says opponents; the code not checked for allies).
6. **A held member dies to the next blow.** The Banite priests open with Hold Person: hold or kill the priests first,
   and whatever stands beside a held member; reload when round 1 leaves one held beside a foe.
7. **A foe hurt before his turn can't cast that round** (the same rule as ours in rule 1). Against a crowd of
   casters, **spread the damage:** one hit or one missile per caster, area spells on the groups, Magic Missile on the
   untouched, rather than killing them one at a time. Hitting a caster after BEGINS CASTING is usually too late.
   *code* (the Silver Blades rebuild: damage clears the cast-allowed byte the monsters' spell choice checks) + *seen*
   (Player 161, the Dreadlord, d11: all 17 down, nobody dead; the Lead 2026-12-12 15:11)

**Jeremy's standing rules** (2026-12-13, through the Lead; doctrine P6, P9, X6 and section S)
- **Every spell a set fight needs is available at its start** (2026-12-15): spend freely before it (every caster's
  attack spells from round 1, no casters on GUARD) when a rest and memorizing fit in between; hoard only what it
  needs and can't be got back.
- **Before every set fight, every caster's whole spell list against the foe sheet**, not the last fight's loadout, and
  **one strategy chosen from the sheet** (doctrine section S: S1 "wall and burn" for many melee foes plus casters with
  little magic resistance; S2-S7 on trial).
- **Fail fast:** a try stops at the first death; up to 5 round-1 restarts a set fight, each with a new seed.
- **Haste only when absolutely necessary:** whether Silver Blades' Haste ages is open (guide → combat, 2026-12-12).

**The check** (section 8; section 9 for the foes)
1. **Every spell slot filled?** (2026-12-12: the party went in with 18 empty.)
2. **What do the casters know but haven't memorized?** Read each book and scroll against the fight ahead
   (2026-12-12: Mass Invisibility, Silence and Disintegrate were known and unused). A scroll casts with no level check.
3. **Which spell beats each foe here, and which fail?** Section 9. **And a foe sheet from the monster records before every set fight:** sees invisible, immunities (hold,
   fire, cold, lightning), magic resistance, save vs spell, HP, their spells (the Dreadlord's would have saved two
   tries: all three kinds see invisible; he can't be held, burned, frozen or shocked; the Lead 2026-12-12).
4. **Long buffs in camp, short ones held for the pivotal round** (sections 2 and 3). **Haste is castable in camp but
   short (3 + 1 a level): cast it on the doorstep.**
5. **Will the buffs still be up at round 1?** Count the clock from the casting to the trigger: a step is 1 minute, 10
   with SEARCH on (2026-12-12: 15 steps with SEARCH on to the Golden Warrior, and every buff had run out). **SEARCH off
   for the last approach; cast on the doorstep; the globes last.**
6. **Who casts from where** (rule 1), **who holds whom** (rule 6), **where each area spell lands** (rule 5).
7. **Wands, necklaces and scrolls to the members who can't cast:** every turn an area attack against a big band.
8. **After two losses:** name each counter in section 9 not yet tried before calling the fight stuck.

---

## 1. The rules and their sources

1. **Casting time.** The table's delay (byte 12) ÷ 3 is how far the caster's initiative drops: 0 goes off at once
   (every magic-user 1st and 2nd; Dimension Door, Globe of Invulnerability, Delayed Blast Fireball, Power Word Stun:
   delay 1; Heal: 0), 1 for magic-user 3rd-5th, 2 for 6th-level and Mass Invisibility, 1-3 for clerics (Bless, Slay
   Living, Harm 3). *code* (START.EXE table; GAME.OVR 0x14C0F in Pool, the same in our Curse code) + *seen* (Player 132:
   Hold Person, Fireball and Hold Monster ask for their targets later in the round; a member hit before acting has no
   CAST) + *book* (Journal p.11).
2. **Bless** doesn't reach a member adjacent to a monster when cast. *book* (Journal p.21) + *code* (Pool's and Curse's
   handler). **Mass Invisibility** in a fight skips anyone with a foe beside them; cast before a known fight it has no
   time limit and covers everyone. *the Lead, 2026-12-12*
3. **Prayer and Silence:** auras on their carrier, Prayer 6 squares (the effect sits on the caster: spell table area
   0), Silence 1 square, either side, no save for the neighbours; Silence out of combat silences the whole party.
   **A made save cancels Silence on its target** (the spell table's save entry), so the aura exists only when the
   target fails: aim it at a foe caster among casters, never our own. *code* (the rebuild's EffPrayer and
   TriggerEffect; `docs/strategy/lookups.md` 2026-12-12, items 1-2, and 12:15, the correction; corrects this primer's
   first reading). Player 159's test fits: DURGIN saved it off every time (g31, g32).
   Film g21's "IS AFFECTED BY PRAYER" lines are the aura reaching each member. A fallen caster's Prayer reaches no one (Combat 152-153: a fallen figure has arena size 0).
4. **Globes:** *code* (`silver-blades-plan.md` section 4).
5. **Areas:** Fireball radius 3 (area byte 11), Ice Storm radius 2 (10), Cloudkill the 3x3 round its cell. *seen* +
   *code* (Player 132). Cloudkill: 4 HD or less die, 5 HD save at -4, 6 HD save, 7 HD and up untouched. Death Spell: no
   save, no magic resistance, 8-160 hit-dice points, 9 HD and up immune. *code* Whether it kills our own of 8 HD or
   less inside it: **open** (the plan's reading; the Journal says opponents).
6. **Held members:** *seen* (Players 133, 155).

## 2. Before the fight (in camp, on the doorstep)

Durations from the game's table (minutes). **Haste is castable in camp** (*seen*, Player 159, film g21, frames
0067-0070: NESSA CASTS HASTE, NESSA and ALWYN ARE HASTENED); it is short (3 + 1 a level): cast it on the doorstep.

| Spell | Class, level | Lasts | Notes |
|---|---|---|---|
| Strength | MU 2 | 60 a level (camp only) | 1-8 Strength by class |
| Enlarge | MU 1 | 10 a level | ogre strength at caster 6, fire giant at 10 *book*; never on a member already stronger (DURGIN's 24) |
| Resist Fire / Resist Cold | C 2 / C 1 | 10 a level | half damage, better saves *book*: red dragons, pyro-hydras, fire giants / the crevasses, frost giants |
| Protection from Normal Missiles | MU 3 | 10 a level | |
| Protection from Evil 10' (cleric) | C 4 | **10 a level** | the cleric's version lasts five times the magic-user's: the party's evil-foe buff |
| Protection from Evil | C 1 / MU 1 | 3 / 2 a level | +2 saves and -2 to the evil attacker's hit *code* (EffProtEvil): helps against the priests' Holds |
| Shield | MU 1, self | 5 a level | stops Magic Missile |
| Mirror Image | MU 2, self | 2 a level | 1-4 images |
| Invisibility, Invisibility 10', **Mass Invisibility** | MU 2 / 3 / 7 | until the member attacks or casts | the 10' version takes members adjacent to the caster; Mass Invisibility everyone (rule 2); -4 to melee against them and no ranged aim *book*; some monsters see invisible |
| Barkskin | druid 2 | **permanent** until dispelled (*code*, Combat 157: the table's 0 + 0 a level is the effect engine's "no end"; section 7) | AC -1 *book*; in the code -1 to the attacker's roll and +1 to the wearer's saves (not against element bit 3) |
| Minor Globe / Globe of Invulnerability | MU 4 / 6, self | 1 a level | **last** (rule 4) |
| Fire Shield | MU 4, self | 2 + 1 a level | attackers take double back; attuned to fire or cold *book* |

## 3. At the pivotal moment

| Spell | Lasts | Notes |
|---|---|---|
| Haste (MU 3) | 3 + 1 a level | the caster's level of members; whether it ages a year here (the Journal says so) is **open** |
| Bless (C 1) | 6 | before contact (rule 2) |
| Prayer (C 3) | 1 a level | an aura from the caster, 6 squares (rule 3); keep him up |
| Spiritual Hammer (C 2) | 1 a level | a magic weapon at range |
| Dispel Evil (C 5) | 1 a level | AC 7 better against summoned evil; a hit dispels the summoned one unless it saves *book* |
| Slow (MU 3) | 3 + 1 a level | the caster's level of foes; cancels their Haste |

## 4. Disablers

| Spell | Takes | Rules |
|---|---|---|
| **Hold Monster** (MU 5) | up to 4 creatures of any kind | save -3 on one, -1 on two, 0 on three or four: **one target for the best odds**; the red dragons and storm giants fall to it *code* + *seen* |
| Hold Person (C 2 / MU 3) | up to 3 / 4 | the same save modifiers; **probably no creature-type test** (*code*: the rebuild's SpellHold has none, as Player 133 read; the plan read non-humans as immune); target selection might still filter: Combat to confirm. It works on the Black Circle's men, Banite priests, Dread Guards and Fire Knives either way |
| Sleep (MU 1) | 4d4 hit dice | nothing of 5 HD or more *book* |
| Stinking Cloud (MU 2) | the 2x2 from the aim | a short range: mind our own *book* |
| Cloudkill (MU 5) | 3x3 | rule 5 |
| Death Spell (MU 6) | 8-160 HD points | rule 5: driders, hatchlings, lizard men, medusae; never storm giants, worms, umber hulks |
| Power Word Stun (MU 7) | one | by current HP: 30 or less 4d4 rounds, 60 or less 2d4, 90 or less 1d4, above 90 nothing *code* |
| Confusion (MU 4) | 2-16 | best on crowds *book* |
| Fear (MU 4) | its area flee | *book* |
| Fumble (MU 4) | one | can't move or attack; on a save, slowed *book* |
| Charm Monster (MU 4), Charm Person (MU 1), Charm Person or Mammal (druid 2) | | charm lasts 60 + 60 a level *code* (table) |
| **Silence 15'** (C 2) | an aura: everyone within 1 square of the carrier, either side | a made save by the target cancels it; if he fails, his neighbours are silenced with no save: they can't cast or use items and lose a spell being cast (*code*, lookups.md 2026-12-12 and 12:15; Player 159's DURGIN saved it off): **aim it at a foe caster standing beside other casters**, never our own; never in camp |
| Feeblemind (MU 5) | one | no spells; only Heal or the town temple's HEAL lifts it *seen* |
| Sticks to Snakes (C 4) | one | no movement or casting *book* |
| Faerie Fire (druid 1) | one | outlines the invisible, +2 to hit it *book* |
| Entangle (druid 1) | an area | **in Curse it did nothing in a 3D area: wilderness only** (Silver Blades **open**) |

## 5. Damage

| Spell | Damage | Notes |
|---|---|---|
| Magic Missile (MU 1) | (level + 1) ÷ 2 missiles of d4+1, all on one target | at once; no save; the Dreadlord's weakness *code* |
| Fireball (MU 3) | level d6, save half | radius 3; only the screen's corner squares and those above and below them are safe; CENTER first *book* + *seen* |
| Lightning Bolt (MU 3) | level d6, save half | a line, bounces back off walls: the caster too *book* |
| Ice Storm (MU 4) | 3d10, no save | radius 2; passes a Minor Globe *code* (Curse) + *book* |
| Cone of Cold (MU 5) | grows with level, save half | a cone *book* |
| Delayed Blast Fireball (MU 7) | as Fireball, stronger | passes both globes; at once *book* + *code* |
| Disintegrate (MU 6), Flesh to Stone (MU 6) | one target destroyed / stoned on a failed save | magic resistance may skip them (**open**) |
| Flame Strike (C 5), Slay Living (C 5) | a column of fire / death, or 2d8+1 on a save | |
| Harm (C 6) | touch, no save, no to-hit: leaves 1-4 HP | Wisdom 17 |

## 6. Healing and the rest

- Cure Light 1d8; Cure Serious 2d8+1; Cure Critical 3d8+3; **Heal** all but 1-4 HP, and disease, blindness and
  feeblemind (at once). *book* + *code* (Curse)
- **Slow Poison and Neutralize Poison are camp only here** (the table): a member poisoned in a fight waits for the
  camp. *code*
- **FIX heals but brings no spells back:** MEMORIZE and REST. *seen* (Player 133)
- Raise Dead (C 5, camp): not elves. Stone to Flesh (MU 6). Dispel Magic: frees the held, slowed and nauseated *book*.
- Camp only: Read Magic, Friends, Find Traps, Knock, Strength, Cure Disease, Slow Poison, Neutralize Poison, Raise
  Dead.

## 7. Where the Journal and the game differ, or are open

| Item | The Journal | The game |
|---|---|---|
| Haste | castable before a fight | castable in camp (*seen*, Player 159, film g21); short (3 + 1 a level): cast on the doorstep |
| Silence 15' | the target and everyone beside him | an aura: everyone within 1 square of the carrier, either side, no save for them; a made save cancels it on the target (*code*, lookups.md 12:15; the Journal is right on the reach) |
| Hold Person | humans and the like | **a race test:** a target whose race is 0 or 7 ("monster") saves at once; elves, half-elves, dwarves, gnomes, halflings and humans (1-6) can be held (*code*, Combat 156: Talonius' Silver Blades magic.pas ApplyEffectToTargets for spells 23 and 49; not filmed). Hold Monster has no such test |
| Haste's ageing | a year a cast | **a year at the cast, camp or fight, once for each Haste** (*code*, Combat 156: HasteSlowLogic runs the Haste's handler on each target at once, and EffHasted marks its effect so it ages only the first time; not filmed). Curse differs: a camp Haste ages nobody, the fight ages at a round's start (Combat 155, *seen*) |
| Ice Storm | 3-50 in the scan | 3d10 (Curse's code; 3-30 in silver-blades.md's reading) |
| Entangle | holds | **does nothing** in this game (*code*, Combat 156: the rebuild's SpellEntangle is empty) |
| Death Spell | the foes in the area | **no side test:** 4d20 x 2 points spent on the area's figures in list order (1, 2, 8, 16 or 20 by level; 162 above level 8), our own too if the area reaches them (*code*, Combat 156: SpellDeathSpell) |
| Prayer, its caster down | | reaches no one while he is down (his area's size set to 0: PutOutOfPlayWithStatus, *code*, as Pool and Curse) |

| Barkskin's time | | **permanent: it lasts until dispelled** (*code*, Combat 157: spell 90, the druid's level 2, its table entry 0 + 0 a level, effect 13; AddEffect takes 0 minutes for no end, the clock (TimeOutEffects) passes over it, and 13 is not among the effects a fall to 0 hit points removes; not filmed). Cast it once and it stays, through rests and fights |

For Combat (DOSBox): the lines above are read from the code (Combat 156-157), none filmed.

## 8. Before every hard fight: the spell check

The card's list, in full: every slot filled; what's known and not memorized; the counters for these foes (section 9);
long buffs in camp and short ones held; the clock from the casting to round 1 (SEARCH off on the last approach; a step
is 10 minutes with it on); who casts from where and who goes first if the foes act first; area spells clear of our own;
wands and necklaces to the non-casters; after two losses, the untried counters named.

**A story NPC acts on her own:** VALA breaks her own invisibility and can't be told where to stand: plan as if she is in
contact from round 1. Her death isn't a failure if she can be raised. *Jeremy* (2026-12-12)

## 9. By foe

From `silver-blades-plan.md` section 4's table (*code*: the monster records MON1CHA/MON1SPC) and the Player's fights.

| Foe | Use | Don't |
|---|---|---|
| **Banite priests and clerics** (human, cleric 12, 72 HP; they open with Hold Person) | **hold them first** (Hold Person or Hold Monster); **Mass Invisibility on the doorstep** (invisible members can't be aimed at by their Holds); Silence aimed at a priest standing among the others (if he fails, his neighbours are silenced; rule 3); Protection from Evil on the front (+2 saves against their Holds); Fireball, Ice Storm; kill whatever stands beside a held member | Death Spell, Cloudkill (12 HD) |
| Black Circle men, Dread Guards, Fire Knives (poison blades: save or die) | Hold Person; strike the held | melee with the unheld Fire Knives |
| **BC lords, legionaires, legion wizards** (act first, close at once) | wands and necklaces from every non-caster; Haste, Prayer, Hold Monster in round 1; the wizards save against most holds: damage them | waiting a round |
| **Red dragon hatchlings** (eight, three attacks) | Resist Fire on all first; Cloudkill or Death Spell on a clump; Fireball | blades alone |
| Red dragons, sub-adult and ancient | **Hold Monster, then one blow each**; Resist Fire | Hold Person |
| **Driders** (MR 15; act first) | **Death Spell**; charge them (a hit drider loses its spell); Hold Monster; Fireball; a Minor Globe stops all their spells | Hold Person, Cloudkill |
| Iron golems | +3 weapons; Lightning slows them 3 rounds | **every spell is cancelled; fire heals them** |
| **Storm giants** | **Hold Monster on them first, before Haste**; Fireball, Ice Storm, Disintegrate; a Minor Globe stops their Lightning | Death Spell, lightning |
| Fire / frost giants | the other element; Hold Monster | their own element |
| Pyro-hydras | Resist Fire on the front; Hold Monster, Ice Storm, Cone of Cold | fire |
| Remorhaz, purple worms | Hold Monster; damage; Power Word Stun (1d4 rounds) | Death Spell, Cloudkill |
| Medusae, basilisks, cockatrices | Cloudkill, Death Spell, Hold Monster; a readied mirror or the Silver Shield reflects the gaze (a mirror takes the shield hand) | |
| Umber hulks | Hold Monster; damage | Death Spell |
| Lizard men, the Lizard King and his snakes | Cloudkill, Sleep, Death Spell; Fireball and Ice Storm on the snakes before they close; Neutralize Poison memorized | |
| **The Dreadlord** (18 HD, 135 HP) | Globe of Invulnerability on every magic-user before the door (stops all his spells but Hold Monster); **Magic Missile**; Disintegrate or Flesh to Stone (scrolls); Feeblemind; Harm; weapons, backstab | fire, cold, lightning, sleep, charm, fear, hold, poison, Death Spell, Slay Living, Stinking Cloud |
| The Golden Warrior's band (the Warrior: fighter 15, 120 HP; dread guards: fighters 13, 78 HP; Banite priests: clerics 12, 72 HP; medusae 6) | Hold Monster takes the Warrior either way; Hold Person too if it has no type test (section 4); Hold Person on the priests and Dread Guards; mirrors | |
| Sargatha's horde (cockatrices, storm giants, medusae, Banite priests, dread guards) | Hold Monster on the storm giants first; the priests' Holds next | |

A foe not listed: read its record (creature type, size, hit dice, immunities) as Pool's primer section 9.1 does, once
Silver Blades' spell tests are read from the rebuild.
