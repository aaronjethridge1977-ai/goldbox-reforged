# Pools of Darkness: the spell primer

For the Player: what to cast before a fight, what is short, what lasts, what works only on members no foe is touching,
and what beats each foe. Built as Pool's and Silver Blades' (`poolrad-spells.md`, `silver-blades-spells.md`) by the Curse
guide, 2026-12-12, before the Player starts the game: from the Journal's spell chapter (PDF pages 11-14, `.lab/books`),
Pools of Darkness' own spell table (GAME.EXE, EXEPACK'd: the names at image 0xF260 in 35-byte entries, the 16-byte
table at 0x1039A, the same layout as Silver Blades'), `pools-of-darkness.md` and what Silver Blades taught. **Nothing
here has been seen in Pools of Darkness yet.** A rule carried from Silver Blades says so; check each in the first fights.

**Units.** A round is one minute; a step one minute (ten with SEARCH on). "Level" is the caster's level.

**Our party's casters** (decided: Jeremy, 2026-12-12; `pools-of-darkness.md` section 1): GARRET (fighter 15), KELVAN
(ranger 14), NESSA (magic-user 15), TOMAS and ALWYN (clerics 15), and a new human fighter 14 made in Pools. DURGIN and
VALA stay behind (Durgin's fighter cap; Silver Blades' NPCs can't be imported). No thief: **keep Knock on NESSA** for
the one locked chest and Myth Drannor's wall (section 1 of the strategy file). **The import leaves memorized spells empty:**
rest before the first fight (*seen*, Player 163).
- **NESSA** (magic-user 15, Int 16): spell levels 1-7 now; **8th at magic-user 16** (Int 16 is enough); **never 9th**
  (it needs Int 18).
- **ALWYN** (cleric 15, Wis 17): levels 1-6 (6th needs Wis 17); **never 7th** (it needs Wis 18 and level 16).
- **TOMAS** (cleric 15, Wis 16): levels 1-5 only (no 6th below Wis 17).
- **KELVAN** (ranger 14): druid 1st-2nd and magic-user spells from 9 (how many levels at 14: **open**, his sheet will
  show); druid 3rd at ranger 16.
- **Scrolls:** with DURGIN gone, only NESSA, KELVAN (magic-user spells from ranger 9) and the clerics (cleric scrolls) read them.
*book* (Journal pp.2-3, 9) + `silver-blades-plan.md` section 4.

## The card (read it at every loadout review and every fight's door)

**The rules** (section 1 has the sources)
1. **Most spells go off later in the round, and a hit on the caster first loses them.** Cleric and druid spells and
   magic-user spells of 3rd level and up: BEGINS CASTING, then the aim later in the round (Silver Blades: a member hit
   before his turn gets no CAST that round). At once: magic-user 1st and 2nd level, Dimension Door, Globe of
   Invulnerability, Delayed Blast Fireball, Power Word Stun, Mind Blank, Power Word Blind, Power Word Kill, and Heal.
   **Seen in Pools: a higher-level spell's aim opens on the caster's next action, not at once** (the Lead, 2026-12-13, from Players 166-167): count
   that delay in every round-1 plan (aim where the foes will be, and expect the caster to be a target meanwhile).
2. **Bless, and Mass Invisibility cast in a fight, skip every member a foe is touching.** Bless before the lines meet;
   Mass Invisibility on the doorstep covers everyone, with no time limit (Silver Blades' rule).
3. **Prayer and Silence are auras on their carrier.** Prayer sits on the caster: everyone within 6 squares of him gets
   it (ours +1 to attack and saves, theirs -1). **Silence silences everyone of either side within 1 square of its
   carrier, with no save for the neighbours** (they can't cast or use items, and lose a spell being cast); **but a made
   save cancels it on the carrier.** So aim it at a foe caster standing beside other casters: if he fails, he and his
   neighbours are silenced. Not on our own fighter (he saves it off; that works only in Curse); never in camp (it
   silences the whole party there). **The best carrier is often not a caster** (Jeremy, 2026-12-12; checked,
   lookups.md 11:35: save vs spell, no modifier; magic resistance counts on the target only): pick the foe beside their casters likeliest to fail his save and least likely to move, as in
   `silver-blades-spells.md` rule 3. **Otto's Irresistible Dance first: a dancer always rolls 1, so Silence on him never fails.** None of the party's blessings stack (the Journal).
4. **The globes stop our spells too:** buff first, globe last. Ice Storm passes a Minor Globe; Delayed Blast Fireball
   passes both.
5. **No ally inside an area spell:** Fireball (indoors only the three squares in each screen corner are safe from a
   centred blast; outdoors a little smaller), Ice Storm, Cloudkill, Lightning Bolt's 8-square line (it bounces back off
   walls), Meteor Swarm's path, Blade Barrier's ring, Death Spell and Power Word Kill's areas. **Cone of Cold starts at
   the caster** and passes through our own figures: keep allies off its lines (the Lead, 2026-12-13, from Players 166-167) + *code* (lookups.md).
6. **A held member dies to the next blow** (Silver Blades): hold or kill the holders first.
7. **Know the passage:** most magic items, scrolls and wands among them, are destroyed going between the Realms and an
   outer dimension. **Spend the scrolls before a passage, or store them with Elminster, and copy the ones worth
   copying first** (NESSA's scroll from the mayor still holds Stone to Flesh).
8. **A foe hurt before his turn can't cast that round** (the same rule as ours in rule 1). Against a crowd of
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
- **Haste only when absolutely necessary:** in Pools it ages every target a year (in camp: *seen*; in a fight: open).

**The check** (section 8; section 9 for the foes)
1. **Every spell slot filled?** At this level the slots are many: 18 were empty at the Golden Warrior.
2. **What do the casters know but haven't memorized?** Books and scrolls against the fight ahead.
3. **Which spell beats each foe here, and which fail?** Section 9: many foes here resist magic (Pets of Kalistes 85%,
   rakshasas below 8th level, Bane minions against charm, fear, poison and death magic). **And a foe sheet from the monster records before every set fight:** sees invisible, immunities (hold,
   fire, cold, lightning), magic resistance, save vs spell, HP, their spells (the Dreadlord's would have saved two
   tries: all three kinds see invisible; he can't be held, burned, frozen or shocked; the Lead 2026-12-12).
4. **Long buffs in camp, short ones held for the pivotal round.** Haste is short: on the doorstep, and **never in camp:
   in Pools it ages every target a year** (*seen*, Player 163).
5. **Will the buffs still be up at round 1?** Count the clock from the casting to the trigger (10 minutes a step with
   SEARCH on). SEARCH off for the last approach; cast on the doorstep; globes last.
6. **REST, not FIX, brings spells back** (FIX only heals here), and **some areas refuse REST and FIX**: memorize before
   them, and save every spell a later fight in there needs.
7. **Who casts from where, who holds whom, where each area spell lands.**
8. **Wands, necklaces and scrolls to the members who can't cast.**
9. **The finale's last fight (Gothmenes) blocks all casting and all item use, ours and theirs: scrolls, wands and
   potions too, and camp casting and FIX.** Buffs cast before it survive, and worn magic items keep working: **buff
   everything you can and drink what you need before it**, and arm the fighters and archers. Our to-hit falls by 7 and
   theirs rises by 6, or ours by 11 and theirs by 8. **Answer NO to his offer**: NO brings fewer minions and the milder
   numbers (by the script's order); YES leads to the lethal word (in `.lab`). The fights before it (the minions,
   Xoham) allow spells.
10. **After two losses:** name each counter in section 9 not yet tried before calling the fight stuck.

---

## 1. The rules and their sources

1. **Casting time:** the table's delay (byte 12) ÷ 3 is the caster's drop in initiative. 0 at once: magic-user 1st-2nd
   (delay 1-2), Dimension Door, Globe of Invulnerability, Delayed Blast Fireball, Power Word Stun, Mind Blank, Power
   Word Blind, Power Word Kill (1), Heal (0). 1: magic-user 3rd-5th, Otto's Irresistible Dance, the druid's, Energy
   Drain, most cleric 1st-4th. 2: magic-user 6th, Mass Invisibility, Mass Charm, Prayer, Cure Serious and Critical
   Wounds. 3: Bless, Curse, Resist Cold, Raise Dead, Slay Living, Harm, Blade Barrier, Meteor Swarm, Monster
   Summoning, Destruction. *code* (the table) + *seen* in Silver
   Blades (Player 132).
2. **Bless** reaches no one adjacent to a monster and doesn't stack. *book* (Journal p.11) **Mass Invisibility:** Silver
   Blades' rule (the Lead, 2026-12-12).
3. **Prayer and Silence:** auras on their carrier, Prayer 6 squares, Silence 1 square, either side, no save for the
   neighbours; a made save cancels it on its target (Pools' spell table), so aim it at a foe caster among casters;
   Silence out of combat silences the whole party. *code* (the rebuild's EffPrayer and TriggerEffect;
   `docs/strategy/lookups.md` 2026-12-12, items 1-2, and 12:15, the correction). A fallen caster's Prayer reaches no one (Combat 152-153: a fallen figure has arena size 0).
4. **Globes:** Silver Blades' code; the Journal agrees (Minor Globe levels 1-3, Globe 1-4).
5. **Areas:** *book* (Journal pp.13-14); Fireball's radius-3 and Ice Storm's radius-2 readings are Silver Blades'.
6. **Held members:** *seen* in Silver Blades (Players 133, 155).
7. **The passage:** *code* (main chat 163, ECL1 block 18: every magical item type taken, but the vorpal long sword and the
   Ring of Wizardry, and drow gear into the Web) + *book* (Manual p.10).

## 2. Before the fight (in camp, on the doorstep)

Durations from the game's table (minutes).

| Spell | Class, level | Lasts | Notes |
|---|---|---|---|
| Strength | MU 2 | 60 a level (camp only) | |
| Enlarge | MU 1 | 10 a level | stronger with the caster's level |
| Resist Fire / Resist Cold | C 2 / C 1 | 10 a level | half damage, saves +3 *book*; Ice Storm ignores Resist Cold |
| Protection from Fire (druid 3) | | **until used up or dispelled** (a 0 duration is permanent: *code*) | a ranger gets the druid's form: it soaks 12 HP a level of fire, then ends; others get Resist Fire's *code* + *book*; **Protection from Fire and Resist Fire don't stack**; the soak works only on a ranger (the Lead, 2026-12-13, from Players 166-167) |
| Protection from Normal Missiles | MU 3 | 10 a level | |
| Protection from Evil 10' (cleric) | C 4 | 10 a level | the long party buff against evil foes |
| Protection from Evil | C 1 / MU 1 | 3 / 2 a level | +2 AC and saves against evil attackers |
| Barkskin | druid 2 | 4 + 1 a level | AC 1 better |
| Shield | MU 1, self | 5 a level | stops Magic Missile |
| Mirror Image | MU 2, self | 2 a level | 1-4 images |
| Invisibility, Invisibility 10', Mass Invisibility | MU 2 / 3 / 7 | until the member attacks or casts | -4 to melee against them, no ranged aim; **Bane minions see invisible** |
| **Mind Blank** | MU 8 | **until dispelled** (a 0 duration is permanent: *code*) | cancels **charm, confusion, hold, feeblemind and fear** (*code*): against Bane minions' hold spells and the drow's |
| Minor Globe / Globe of Invulnerability | MU 4 / 6, self | 1 a level | last (rule 4) |
| Fire Shield | MU 4, self | 2 + 1 a level | attackers take double back |
| Fire Touch, Iron Skin | MU 5 | 1 a level | not in the Journal; a magic-user **created** in Pools with 5th-level slots knows them (*code*); an imported one shows it in the book (the import copies a stray byte into it; *seen*, Player 163): whether it casts is **open**. Fire Touch: 2d6 magic fire on the carrier's target in a fight, save half; Iron Skin: AC and rear AC 4 better |

## 3. At the pivotal moment

| Spell | Lasts | Notes |
|---|---|---|
| Haste (MU 3) | 3 + 1 a level | the caster's level of members; **ages every target a year when cast in camp** (*seen*, Player 163, Phlan; reloaded; the Journal says a year, and the rebuild's Haste routine misled the first answer); in a fight: **open**. Never cast it in camp |
| Bless (C 1) | 6 | before contact |
| Prayer (C 3) | 1 a level | an aura from the caster, 6 squares (rule 3) |
| Blade Barrier (C 6) | 3 a level | **4 squares; 8d8 a turn to any figure inside; a made save avoids it; the computer won't step into it** (the Lead, 2026-12-13, from Players 166-167): **best as a wall** across the way their melee must come (doctrine S1, "wall and burn"); not an attack on a crowd already in contact |
| Spiritual Hammer (C 2) | 1 a level | |
| Dispel Evil (C 5) | 1 a level | against summoned evil |
| Slow (MU 3) | 3 + 1 a level | the caster's level of foes |

## 4. Disablers

| Spell | Takes | Rules |
|---|---|---|
| **Hold Monster** (MU 5) | up to 4 of any kind | Silver Blades: save -3 on one target, -1 on two: one target for the best odds |
| Hold Person (C 2 / MU 3) | up to 3 / 4 | no creature-type test in SpellHold (*code*); target selection not fully traced: Combat to confirm; **works on the Vaasan warriors**, and a held one dies to one blow (the Lead, 2026-12-13, from Players 166-167) |
| Hold Animal (druid 3) | normal and giant animals only | *book* |
| **Power Word Stun / Blind / Kill** (MU 7 / 8 / 9) | one / one / about 120 HP of foes | **at once, no save**: Stun by current HP (Silver Blades: 30 or less 4d4 rounds, 60 2d4, 90 1d4, above 90 nothing); Blind strikes one blind; Kill slays foes worth about 120 HP *book* |
| Otto's Irresistible Dance (MU 8) | one (touch) | its AC 4 worse and every save against magic failed: then the rest of the spells land *book* |
| Mass Charm (MU 8), Charm Monster (MU 4), Charm Person (MU 1) | many / few / one | Bane minions can't be charmed |
| Death Spell (MU 6) | an area | **magic resistance and immunities stop it here** (*code*, unlike Silver Blades); no save; **it can kill our own of 8 HD or less inside it** (no side filter); above 8 HD a target costs 162, more than the 160 budget, so 9 HD and up are safe (*code*); Bane minions and Pets of Kalistes shrug it off |
| Cloudkill (MU 5) | 3x3 | Silver Blades: 4 HD or less die, 7 HD and up untouched |
| Confusion, Fear, Fumble (MU 4) | 2-16 / an area / one | Bane minions ignore fear |
| Feeblemind (MU 5) | one | no spells; only Heal lifts it |
| **Silence 15'** (C 2) | an aura: everyone within 1 square of the carrier, either side | a made save by the target cancels it; if he fails, his neighbours are silenced with no save: they can't cast or use items and lose a spell being cast (*code*, lookups.md 12:15): **aim it at a foe caster standing beside other casters**, never our own; never in camp |
| Sleep, Stinking Cloud | | low foes only at these levels |
| Sticks to Snakes (C 4) | one | no movement or casting |
| Destruction (C 7) | one | death, no save; magic resistance may stop it *book* |
| Energy Drain (C 7) | one | drains levels *book* |

## 5. Damage

| Spell | Damage | Notes |
|---|---|---|
| Magic Missile (MU 1) | (level + 1) ÷ 2 missiles of d4+1, one target | at once; no save *code* (Combat 117) |
| Fireball (MU 3) / Delayed Blast (MU 7) | level d6, save half | Delayed Blast passes both globes, at once |
| Lightning Bolt (MU 3) | level d6, save half | 8 squares, bounces off walls |
| Ice Storm (MU 4) | 3d10, no save | full damage through Resist Cold; passes a Minor Globe |
| Cone of Cold (MU 5) | grows with level, save half | **starts at the caster** (keep allies off its lines); **drow magic resistance shrugged it off** (the Lead, 2026-12-13, from Players 166-167) |
| Meteor Swarm (MU 9) | 10-40 to anything in the path | four spheres *book* |
| Flame Strike (C 5) | 6d8 on a failed save | *book* |
| Disintegrate (MU 6), Flesh to Stone (MU 6) | one target, a save | magic resistance may stop them |
| Harm (C 6) | leaves a living foe 1-4 HP | touch |
| Slay Living (C 5), Destruction (C 7) | death (Slay Living: 2d8+1 on a save) | **Slay Living failed twice on level-18 fighters** (they save well): not on high-level fighters (the Lead, 2026-12-13, from Players 166-167) |

## 6. Healing and the rest

- Cure Light 1d8, Serious 2d8+1, Critical 3d8+3; **Heal** (at once) all but 1-4 HP and disease, blindness, feeblemind.
- **Camp only** (the table): Slow Poison, Neutralize Poison (cleric and druid), Cure Disease, Raise Dead, Resurrection,
  **Restoration**, Read Magic, Friends, Find Traps, Knock, Strength. Restoration and Resurrection (cleric 7th) restore
  drained levels and the dead with full HP *book*.
- **REST brings spells back; FIX only heals.** *book* (Card panel 6)
- Monster Summoning (MU 9): one or two powerful creatures fight for the party until the battle ends *book*.

## 7. Open, for Combat's first look in DOSBox

Settled from the rebuild (*code*, `docs/strategy/lookups.md` 2026-12-12): Prayer and Silence are auras, and a made save cancels Silence (rule 3); Hold Person has no type test in
SpellHold; Death Spell can kill our own of 8 HD or less; Mind Blank and Protection from Fire last until dispelled or used
up; Fire Touch and Iron Skin come with a magic-user created in Pools; the finale's cut (below).

**Left for DOSBox:** Haste's ageing in a fight (in camp it ages: seen); Hold Person's target selection; whether an imported magic-user can learn Fire Touch and Iron Skin; which
answer to Gothmenes gives which pair of to-hit numbers; whether block 75 dispels anything by another opcode.

**The finale's magic cut** (*code*, ECL1 block 75 read with `tools/ecl.py --pools`): after Elminster falls, Gothmenes
offers his gem's word if the party will let him go. **NO** (0x9314): "ONLY A FEW" minions come, then the magic cut, then
the fight with Gothmenes, 2 of monster 28 and 2 of monster 3 beside the 8 of monster 9. **YES** asks the word back:
repeating it is a lethal trap (DAMAGE on the party); anything else brings the full force (3 of 28, 3 of 4). Each path
sets three area values just before the fight ("YOU FEEL YOUR MAGIC POWERS SLIPPING AWAY!": [0002] 1, [0001] 8 or 6,
[002F] 245 or 249) and clears them after the win; a loss replays the fight. NO's path (0x9314) writes 6 and 249, the
other 8 and 245. **What they stop** (*code*, `docs/strategy/lookups.md` 2026-12-12, item 7): [0002] is the anti-magic flag: no CAST for us or the
foes, no USE of any item (scrolls, wands, potions), no camp casting or FIX; [0001] is the foes' to-hit (+8 or +6);
[002F] ours (249 is -7, 245 is -11). **Buffs cast before survive; worn magic items keep working.**

## 8. Before every hard fight: the spell check

The card's list. In this game, add: the passage (scrolls copied, spent or stored), the areas with no REST, and the
foes' magic resistance (section 9).

- **A member turned to stone isn't a death:** cure him (Stone to Flesh, a temple) and keep the win. *Jeremy* + the Lead
  (2026-12-12)
- **A story NPC acts on her own** (VALA in Silver Blades broke her own invisibility and couldn't be placed): if one joins
  here, plan as if she is in contact from round 1; her death isn't a failure if she can be raised. *Jeremy*
  (2026-12-12)

## 9. By foe

From the Journal's bestiary (pp.15-18) and the Cluebook as summarised in `pools-of-darkness.md` section 3 (*book*).

| Foe | Use | Don't |
|---|---|---|
| **Bane minions** (black: acid, cold, hold and slow spells; blue: lightning, **strikes against them return double**; red: fire, +2d6 fire a hit). All see invisible | Hold Monster, damage spells, missiles; **no melee on the blue ones**; Resist Fire against the red | charm, fear, poison, Death Spell and other death magic (their immunities stop it: *code*); invisibility |
| **Pets of Kalistes** (AC -1, MR 85%, poison bite at -2 or death, Death Spell and Disintegrate once a day, blink) | weapons and missiles; Neutralize Poison ready; Globe of Invulnerability against their spells | counting on spells (85% fail) |
| Enormous spiders (save or die), gaze spiders (paralysis), stone spiders (petrify), electric spiders (lightning) | mirrors or silver shields against the gaze spiders; Stone to Flesh in hand | |
| **Rakshasas** (Myth Drannor) | **blessed bolts kill them**; spells of 8th and 9th level; +3 weapons and better; Detect Magic shows the disguised | spells under 8th level; +1 and +2 weapons on the strong ones |
| **Large iron golems** (27 HD, poison breath) | weapons; lightning slows them | **fire heals them** |
| Greater margoyles | magic weapons | plain weapons |
| Giant cockatrices, medusae, basilisks | mirrors; Hold Monster; Cloudkill on the small | |
| Walking trees | | confusion (immune) |
| Drow (mages, priests, driders) | **melee and missiles** (doctrine S4, "steel": their magic resistance shrugged off a Cone of Cold (the Lead, 2026-12-13, from Players 166-167)); Globe of Invulnerability; Prayer and protections first (the Testing Ground's 4th trial); charge the casters; Death Spell on driders (Silver Blades) | Hold Person on driders; **damage spells that check magic resistance** |
| **Vaasan warriors** (Vala vs. Vaasa) | **Hold Person, then one blow each** (doctrine S3) (the Lead, 2026-12-13, from Players 166-167) | |
| **High-level fighters** (level 18) | holds, blows, area damage | **Slay Living** (failed twice: they save well) (the Lead, 2026-12-13, from Players 166-167) |
| The gelt (Manshoon's Tower) | invisible members are spared its gaze; Power Word Blind; Traned's silver shield turns it back | |
| Manshoon | strike his book | missiles (immune) |
| Red and black dragons, the dracolich, Thorne | Resist Fire (red); Hold Monster; Ice Storm and Cone of Cold on the red | fire on the red |
| Undead (vampires, spectres, wraiths, the lich) | TURN; Restoration in hand; magic weapons | sleep, charm, hold on undead |
| Tanetal (glabrezu) | weapons made from the arrow (the Cluebook) | |
| **Gothmenes** (the finale) | **every buff and potion before the fight** (they survive; worn items keep working); fighters and missiles; NO to his offer | any spell, scroll, wand or potion during it (blocked for both sides) |
