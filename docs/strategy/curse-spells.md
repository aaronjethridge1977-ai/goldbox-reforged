# Curse of the Azure Bonds: the spell primer

For the Player: what to cast before a fight, what is short, what lasts, what works only on members no foe is touching,
and what beats each foe. Built as the other games' (`poolrad-spells.md`, `silver-blades-spells.md`,
`pools-of-darkness-spells.md`) by the Curse guide, 2026-12-12, from Curse's own spell table (START.EXE, the 41-byte
names at image 0xD3C8 and the 16-byte table at 0xE3CC), our engine's Curse spell code (`scripts/combat/combat_spells.gd`,
whose notes cite Talonius' Curse rebuild, read only, and DOSBox checks), `curse.md` (its sections 1, 3 and 4 summarise
the Manual pp.18-24 and the Cluebook, and its Inbox holds what the lanes have seen) and the rules the other primers
settled. **Where the book and the code disagree, the original's code wins** (Talonius' rebuild through the Lead's
lookups, START.EXE's table). Our engine's code is a copy and can differ: where it does, the line says so and names the
board request. Every *code* line here has been checked against the rebuild (the Lead's lookups of 2026-12-12).

**Units.** A round is one minute; a step one minute (ten with SEARCH on). "Level" is the caster's level. Caster levels
for each spell level: `curse.md` section 2a. Curse's halls cost 1,000 gold a level.

## The card (read it at every loadout review and every fight's door)

**The rules** (section 1 has the sources)
1. **Cleric spells and magic-user spells of 3rd level and up go off later in the round; a hit on the caster first
   loses them.** Cast them from a square no foe can reach this round. At once: magic-user 1st and 2nd, Dimension Door.
2. **Bless cast in a fight skips every member a foe is touching.** Bless before the lines meet, or on the doorstep.
3. **Prayer and Silence are auras on their carrier.** Prayer: everyone within 6 squares of the caster (ours +1, theirs
   -1); **it reaches no one while he's down** (Combat 152-153: a fallen figure has arena size 0, so its aura reaches no one; board, 2026-12-12). Silence: everyone of either side within 1 square of its carrier is
   silenced, no save for them; it ends when the carrier goes down. **Cast Silence on our own fighter beside their
   casters, with none of our casters beside him.** (Our engine differs on both until Combat's fixes: board, the Lead
   10:20.)
4. **A Minor Globe stops every spell of levels 1-3 that reaches its carrier, from either side:** our Bless, Haste and
   other buffs too ("is unaffected"). **Buff first, globe last.** Cure Light Wounds gets through; Ice Storm (4th) passes
   it.
5. **No ally inside an area spell:** Sleep 3x3, Stinking Cloud 2x2 from the aim, Fireball radius 3, **Lightning Bolt's
   7-square line** (it bounces off walls and hits the caster too), Ice Storm, Cloudkill, and **Cone of Cold's and Fear's
   cones, which hit our own figures too** (only the caster is spared).
6. **Magic resistance falls with the caster's level** (Curse's rule): cast your best caster's spells at drow and
   Tyranthraxus; and **a magic-resistant foe with no cleric levels walks through a Stinking Cloud** (drow mages).
7. **A human magic-user can't cast in body armour in a fight** (in camp he can); paladins cast cleric spells in armour.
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
- **Haste only when absolutely necessary:** Curse's Haste ages nobody (curse.md section 4), but it stays a pivotal-round spell.

**The check** (section 8; section 9 for the foes)
1. **Every spell slot filled?** And what do the casters know but haven't memorized?
2. **Which spell beats each foe here, and which fail?** Section 9. **And a foe sheet from the monster records before every set fight:** sees invisible, immunities (hold,
   fire, cold, lightning), magic resistance, save vs spell, HP, their spells (the Dreadlord's would have saved two
   tries: all three kinds see invisible; he can't be held, burned, frozen or shocked; the Lead 2026-12-12).
3. **Long buffs in camp, short ones held for the pivotal round.** **Haste ages nobody in Curse** (the card's warning is
   wrong for the game): use it in every hard fight.
4. **Will the buffs still be up at round 1?** Count the clock from the casting to the trigger (10 minutes a step with
   SEARCH on). SEARCH off for the last approach; cast on the doorstep.
5. **A memorized spell can't be swapped in camp:** plan the door's buffs at the last safe rest.
6. **Who casts from where, who holds whom, where each area spell lands.**
7. **Wands, the Necklace of Missiles, potions and the Dust:** whose, and which round.
8. **After two losses:** name each counter in section 9 not yet tried before calling the fight stuck.

---

## 1. The rules and their sources

1. **Casting time:** the table's delay (byte 12) ÷ 3 drops the caster's initiative: magic-user 1st-2nd and Dimension
   Door delay 1-2 (at once); magic-user 3rd-5th and the druid's 1; Cure Light Wounds, Hold Person, Protection from Evil,
   Dispel Magic 1; Prayer, Cure Serious and Critical, the 4th- and 5th-level cleric spells 2; Bless, Curse, Resist Cold,
   Cure Blindness, Raise Dead, Slay Living 3. *code* (the table; `combat.gd` delay_cast)
2. **Bless:** *code* (the rebuild, `lookups.md` 2026-12-12 10:50, item 1; ours matches): in a fight, a radius-2 burst on the caster's
   side that skips any member with an enemy within 1 square; outside a fight, no adjacency test.
3. **Prayer and Silence:** *code* (the rebuild's EffPrayer, TriggerEffect and EffSilence; `lookups.md` 2026-12-12 10:20, items 1-2):
   Prayer sits on the caster (area 0), 1 round a level, a 6-square aura that stays on him when he falls but reaches no one while he's down (Combat 152-153: a fallen figure has arena size 0, so its aura reaches no one; board, 2026-12-12); Silence's
   cast lands on one creature (its save can't stop it), then silences anyone within 1 square in sight at their turn
   start, with no save, until the carrier goes down; outside combat it is only checked at a combat turn's start.
   **Ours differs:** `prayer()` skips a downed caster and has no Silence aura (sent to Combat, board 10:20).
4. **The globe:** *code* (the rebuild, `lookups.md` 2026-12-12 10:50, item 2; ours matches: every spell of levels 1-3 reaching its carrier,
   either side, Cure Light Wounds excepted; the other cures not traced) + *seen*
   (Player 97: Ice Storm reached Dracandros through his).
5. **Areas:** Pool's shapes (`poolrad-spells.md` rule 5); Lightning Bolt walks 7 squares in Curse (*code*, Combat Chat
   102); Cone of Cold 2 rays, reach (level + 1) ÷ 2 (at least 1), level + level d4 cold, one roll for all, save for half;
   Fear 3 rays, 6 long, a save each or it runs; **both take our own figures in the cone** (*code*, the rebuild, `lookups.md` 2026-12-12 10:50,
   item 4; ours matches).
6. **Magic resistance:** *code* + *seen* (curse.md Inbox, Combat Chats 95 and 120: 15 + 5 a level under 11 for
   Tyranthraxus; a Stinking Cloud reads a non-cleric's resistance at 105-110%).
7. **Armour:** *code* (main chat 158, GAME.OVR 0x2DFD3: no armour test for clerical spells, paladins from 9; a human
   with body armour readied in a fight can't cast magic-user spells) + *seen* (Combat Chat 76: QUICK with MAGIC ON
   still casts for him).

## 2. Before the fight (in camp, on the doorstep)

Durations from the game's table (minutes).

| Spell | Class, level | Lasts | Notes |
|---|---|---|---|
| Strength | MU 2 | 60 a level (camp only) | |
| Enlarge | MU 1 | 10 a level | Curse's Strength by caster level: 18/00 at 6, 19 at 7 up to 22 at 10-11 (*code*); never on a member already stronger |
| Resist Fire / Resist Cold | C 2 / C 1 | 10 a level | salamanders, Crimdrac, the efreeti, red dragons / cold |
| Protection from Normal Missiles | MU 3 | 10 a level | manticores' spikes, archers |
| **Protection from Evil 10'** (cleric) | C 4 | **10 a level** | the long party buff: drow, Bane's priests, the undead |
| Protection from Evil | C 1 / MU 1 | 3 / 2 a level | +2 AC and saves against evil attackers |
| Shield | MU 1, self | 5 a level | stops Magic Missile |
| Mirror Image | MU 2, self | 2 a level | d4 images |
| Invisibility, Invisibility 10' | MU 2 / 3 | until the member attacks | **Tyranthraxus, Dracandros, the black dragon, the rakshasas, drow lords and hell hounds see invisible** (*code*): worth it against margoyles, not against them |
| Minor Globe of Invulnerability | MU 4, self | 1 a level | **last** (rule 4) |
| Fire Shield | MU 4, self | 2 + 1 a level | two forms, chosen at the cast. **Hot:** fire on the caster doubled on a failed save, +2 on his saves against cold. **Cold:** cold doubled on a failed save, +2 against fire. Neither halves the other element. Either way an attacker within 1 square takes double his blow back as magic damage, no save (a many-attack foe can drop mid-flurry). **Expecting cold, take Hot; expecting fire, take Cold** (*code*, the rebuild, `lookups.md` 2026-12-12 10:50, item 3; *seen*) |
| Detect Invisibility | MU 2 | 5 a level | |

## 3. At the pivotal moment

| Spell | Lasts | Notes |
|---|---|---|
| **Haste** (MU 3) | 3 + 1 a level | the caster's level of members; **ages nobody in Curse** (*code* + *seen*) |
| Bless (C 1) | 6 | before contact (rule 2) |
| Prayer (C 3) | 1 a level | an aura from the caster, 6 squares; reaches no one while he's down (rule 3) |
| Spiritual Hammer (C 2) | 1 a level | a magic weapon at range |
| Dispel Evil (C 5) | 1 a level | against summoned evil |
| Slow (MU 3) | 3 + 1 a level | the caster's level of foes; cancels their Haste; shambling mounds |

## 4. Disablers

| Spell | Takes | Rules |
|---|---|---|
| **Hold Monster** (MU 5) | up to 4 of any kind | save -3 on one target, -1 on two: **one target for the best odds** *code* |
| Hold Person (C 2 / MU 3) | up to 3 / 4 | **persons only in Curse:** a creature type over 1 or a size over 1 counts as saved, Hold Monster exempt; save -2 (Hold Person) or -3 on one target, -1 on two (*code*: the rebuild's ApplyEffectToTargets, `lookups.md` 2026-12-12 10:20; ours matches) |
| Sleep (MU 1) | 4d4 hit dice, 3x3 | nothing of 5 HD and up |
| Stinking Cloud (MU 2) | 2x2 from the aim | rule 6: drow mages walk through it |
| **Confusion** (MU 4) | 2d8 in its area, a save each | lasts 2 + 1 a level; each confused turn: 10% flee, 50% lost, 20% attack the nearest (often their own), 20% act normally *seen* |
| **Fumble** (MU 4) | one | helpless for the caster's level in rounds on a failed save, else slowed *seen* |
| **Sticks to Snakes** (C 4) | one under 6 HD | no save: it fights snakes for (caster level ÷ its attacks) turns *seen* |
| Fear (MU 4) | its cone, ours too | a failed save runs *code* |
| Charm Monster (MU 4) | 2d4 budget by hit dice | **a lone target is never taken** (the last pick saves with no roll): use it on groups *code* |
| Charm Person (MU 1) | one person | until it breaks |
| Feeblemind (MU 5) | one | no spells |
| **Silence 15'** (C 2) | its carrier, then everyone within 1 square, either side | no save for the neighbours; they can't cast or use items; ends when the carrier goes down: **on our own fighter beside their casters**, none of our casters beside him (*code*, `lookups.md` 2026-12-12 10:20; ours lacks the aura until Combat's fix) |
| Faerie Fire (druid 1) | one | +2 to hit it; outlines the invisible; a lone target never taken (as Charm Monster) |
| **Entangle** (druid 1) | an area | **does nothing in a 3D-view area** (towns, dungeons): wilderness fights only *seen* |

## 5. Damage

| Spell | Damage | Notes |
|---|---|---|
| Magic Missile (MU 1) | (level + 1) ÷ 2 missiles of d4+1, one target | at once, no save; Shield stops it *code* |
| Fireball (MU 3) | level d6, save half | radius 3; Pool's shapes |
| Lightning Bolt (MU 3) | level d6, save half | 7 squares, bounces: the caster too |
| **Ice Storm** (MU 4) | 3d10 each, no save | cold and magic; passes a Minor Globe *code* |
| Cone of Cold (MU 5) | level + level d4, save half | a cone that takes our own too *code* |
| **Cloudkill** (MU 5) | a 3x3 cloud, range 2, 1 round a level | level 0-4 killed, no save; level 5 saves at -4; level 6 saves; 7 and up, and the already disabled, untouched (*code*, `lookups.md` 2026-12-12 10:20; ours matches) |
| Flame Strike (C 5) | 6d8 fire, save for half | one target, range 6 (*code*, `lookups.md` 2026-12-12 10:20) |
| **Slay Living** (C 5) | slain on a failed save; 2d8+1 on a made one | magic resistance first *code* |
| Poison (C 4) | a save or death | *code* |

## 6. Healing and the rest

- Cure Light 1d8; Cure Serious 2d8+1; Cure Critical 3d8+3 (*code*). Cure Light Wounds is touch and goes off later.
- **Slow Poison works in a fight in Curse** (the table: both); Neutralize Poison is camp only. Raise Dead (C 5, camp):
  not elves.
- **FIX** cures with every cure spell, then memorizes again (Curse's).
- Camp only: Read Magic, Friends, Find Traps, Knock, Strength, Cure Disease, Neutralize Poison, Raise Dead.

## 7. Open

Answered (`lookups.md` 2026-12-12 10:20): Silence, Prayer, Cloudkill, Flame Strike, Hold Person. Our engine's two differences (no
Silence aura; Prayer ending with its caster) are with Combat (board, the Lead 10:20).

Answered (`lookups.md` 2026-12-12 10:50): Bless, the Minor Globe, Fire Shield and the cones; our engine matches the original on all four.
Settled: Prayer's aura reaches no one from a fallen (size-0) caster (Combat 152-153: a fallen figure has arena size 0, so its aura reaches no one; board, 2026-12-12).

## 8. Before every hard fight

The card's list, and:
- **A stoned member isn't a death:** cure him, keep the win. *Jeremy* (2026-12-12)
- **A story NPC acts on her own** (Akabar, Alias, Dragonbait, Dimswart, Olive): plan as if each is in contact from round
  1. **Her death isn't a failure if she can be raised; restore her CON if her HP becomes a problem.** Elves can't be
  raised. *Jeremy* (2026-12-12) + *book* (Manual pp.4, 9)

## 9. By foe

From `curse.md` section 3 (*book*) and its Inbox (*seen*, *code*).

| Foe | Use | Don't |
|---|---|---|
| **Trolls** (the sewers) | Fireball and fire (the Flame Tongue); a member on a fallen troll's square | weapons alone |
| Otyughs | Stinking Cloud; Fireball; Prayer and hold the doorway | |
| **Drow** (Hap's caves; 50% magic resistance) | Minor Globe on a fighter-caster who goes in with a sword; the best caster's spells (rule 6); charge once they've cast; a Swanmay may back away | Stinking Cloud on drow mages (they walk through) |
| **Salamanders** | Resist Fire; fight at the doorway; the Frost Brand; PARLAY SLY at the pools (no fight) | |
| **Efreeti** (the barn, Dracandros' guard) | **Stinking Cloud, then one blow each** on the helpless; Ice Storm | nothing: **Fireball does hurt them**, one point less a die, half on a save (55 HP to 38-40; *seen* + *code*, Combat 152, curse.md Inbox; the older "shrug it off" was a misread) |
| **Crimdrac** (the dracolich) | Magic Missile (surest), Fireball; spread out; Prayer and protections | other attack spells |
| Black dragons | the Dragon Slayer (triple damage); the breath scroll; Haste, Enlarge | Invisibility (they see it) |
| **Dracandros** | **one Ice Storm from within 9 squares** (through his Minor Globe; it killed him in one cast in Player 100's fight); the Dust of Disappearance and a Minor Globe on our side; Hold Monster and Stinking Cloud on his efreeti | blows (he stays invisible), Magic Missile (stopped), level 1-3 spells |
| Wyverns | Protection from Evil on the front, Bless, Prayer, Haste; Neutralize Poison memorized | QUICK |
| **Shambling mounds** | **Magic Missile**; Slow; the Wand of Defoliation; Enlarged fighters | **lightning** (it grows them); most spells; weapons do half |
| Mogion and the bits of Moander | a barrage first (Fireball); Hold Monster, Confusion, Slow on the bits; Slay Living and Poison; the Wand of Defoliation | |
| **Bane's priests** | **hit or hold them first** (their Hold Person leaves a member helpless); **Silence on our own fighter beside them, none of our casters beside him** (rule 3); Protection from Evil 10' | |
| **Dexam** (the beholder) | Haste and Enlarge before; Fireball or swords on the minotaurs; the fighters swarm him; a backstab | **any spell on him** (immune) |
| Manticores | close in; Protection from Normal Missiles | |
| **Rakshasas** | **rush one or two with fighters**; the Blessed Bolts kill one outright; members under a Minor Globe hold their ground | the party's spells (immune) |
| **Thri-kreen** | Hold Monster (not Hold Person: not persons), then blows; kill them fast and move the paralysed out of reach; fight by hand | QUICK (it lost every try) |
| Phase and giant spiders | Slow Poison and Neutralize Poison memorized | |
| Owl bears | nothing: a hug lets go at the bear's next turn | a turn spent freeing a hugged member |
| **Tyranthraxus** | the three artifacts; Hasted, Enlarged fighters at him; Hold Monster and Charm Monster; Fireballs and Lightning on the margoyles and priests first; spread out, off the walls | Invisibility against him (he sees it; it helps against the margoyles) |
| The Beholder Corps (optional) | the Dust of Disappearance on the party first; flee more than three beholders | |
