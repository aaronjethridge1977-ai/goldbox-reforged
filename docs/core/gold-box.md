# The Gold Box system layer (AD&D 1st edition, SSI's twelve Gold Box games)

**Draft 1** (Gold Box Guide 17, 2026-12-13). Semi-portable: written for all twelve Gold Box games; where a game
differs, its line says so and its own file has the detail. It says how this family supplies the means that
`principles.md` names, how its fights work, and Jeremy's standing rules. The rules the Player's fight code cites stay in
`docs/strategy/doctrine.md` (layer 1, the M rules); each game's facts in `docs/strategy/<game>.md` and its spell primer.

## 1. The means, by principle and strategy

| Means (`principles.md`) | Gold Box | Notes |
|---|---|---|
| Damaging wall (wall and burn, the funnel, the killing ground) | Blade Barrier (cleric 6, where the game has it) | Pools: 4 squares, lasts level x3 rounds, 8d8 a turn inside, a made save avoids it, **the computer won't step in**: a wall, not an attack on a crowd |
| Area attack | Fireball, Delayed Blast Fireball (at once; passes both globes), Ice Storm, Cone of Cold (**starts at the caster**), Lightning Bolt (bounces off walls), Cloudkill, Meteor Swarm | **no ally inside, ever** (doctrine M6), unless under a protection that makes it worth it (wall and burn) |
| Disable (hold and cut) | Sleep (low levels), Hold Person (humanoids only), Hold Monster, Stinking Cloud, Slow, Charm, Confusion | each kind's immunities in the primers; a held figure dies to one blow |
| Deny casting (silence the casters) | Silence 15' Radius (an aura on its carrier; neighbours get no save; a made save cancels it on the carrier); damage before the caster acts | the primers' rule 3 |
| Hide (first strike unseen, breaking sight) | Invisibility, Invisibility 10' Radius, Mass Invisibility (cast at the door, lasts into the fight), the Dust of Disappearance | some foes see invisible (the foe sheet) |
| Protection | Resist Fire / Cold, Protection from Fire (soaks only on a ranger), Prayer (an aura, 6 squares), Bless (skips members in contact), Minor Globe, Globe of Invulnerability (stops ours too: buff first, globe last) | none of the blessings stack |
| Speed at a cost | Haste | **Jeremy: only when absolutely necessary.** Ages its targets in Pool and Pools of Darkness (a year each in Pools); not in Curse; Silver Blades open; in Curse a fight's Haste is an area |
| Heal (C11) | the cure spells, Heal, potions (READY first), BANDAGE beside a dying member | |
| Know the enemy (C14) | the foe sheet from the monster records: MR, immunities, saves, sees invisible, spells, HP | before every set fight |
| No fight | parley menus (the script decides, not the tone), bluffs (Charisma: Pools' Steading), WAIT, FLEE | read the script's ON_GOTO |

## 2. How the fights work (the mechanics behind the principles)

- **Turns:** we don't control initiative; each figure acts when its turn comes, and a plan's first moves are written
  in the order members actually act.
- **Casting time (C10):** most spells (cleric, druid, magic-user 3rd level and up) are begun, then go off later in the
  round; **a caster hit before his turn gets no CAST that round, and a hit after he begins loses the spell.** It's
  temporary: next round he casts again. In Pools the aim of a higher-level spell opens on the caster's next action.
  Holds for monsters and party alike.
- **Reach and free attacks:** leaving a foe's reach draws a free attack; an invisible figure draws none.
- **Exposure (C4):** a figure is struck only from the squares next to it; large figures fill more squares. A spell's
  range counts a diagonal step as a half.
- **The computer's choices (C6):** its casters target what they can see; **once nobody is in sight they may turn to
  protecting themselves (the breach) or may move to get sight back (Jeremy, Curse): watch which.** Melee goes for the
  nearest; its casters aim area spells even beside their own side; they raise Minor Globes early (Silver Blades).
- **Morale (C15):** foes flee or surrender after losses; a fight with every foe dead ends at once (ours).
- **Rest (C12):** in Pools REST, not FIX, brings spells back; some areas refuse REST; a rest can be broken by a
  band. Memorize at the last safe rest for the fight ahead.

## 3. Jeremy's standing rules (every Gold Box game)

- **No PC deaths kept** (reload); an NPC who can be raised may die; a stoned member isn't a death.
- **No CON loss;** equipment save edits are fine; the Manual of Bodily Health stays unread.
- **Maxed abilities** at the start (creation or save edit); **train until the hall says "not enough experience"**.
- **Every spell a set fight needs is available at its start;** spend freely before it if a rest and memorizing fit in
  between (doctrine P9, 2026-12-15).
- **Before every set fight, every caster's whole spell list against the foe sheet**, and the estimate
  (`principles.md` Part II).
- **The danger check every round** (C11); a cleric never ends a turn on GUARD at low HP.
- **Fail fast:** a try stops at the first death; up to 5 first-round restarts a set fight, each with a new seed.
- **Haste only when absolutely necessary.**
- **No timer wins:** a fight ended by the game's rounds without a blow never counts.

## 4. Where the detail is

The doctrine (`docs/strategy/doctrine.md`: the M rules, the enemy types, the expedition rules), the spell primers
(`docs/strategy/<game>-spells.md`: each game's card, buffs, disablers, counters by foe), the game files
(`docs/strategy/<game>.md`: the party, the route, the set fights, the Inbox), the playbook (`docs/playbook.md`).
