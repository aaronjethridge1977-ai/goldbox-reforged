# The Fight lane (Jeremy, 2026-12-23 10:43)

**Update (Jeremy, 2026-12-23 13:10): the handoffs below are suspended.** The Player presses on and plays set fights itself (the doctrine, `dqfight.py`; two losses = pass by edit). The six steps and the doctrine still apply to every set fight; the Fight lane now studies past skipped fights for reports to Jeremy.

Every **set fight** is planned and played by the Fight lane (the lane is still named `rematch` in the Lead's tools).
The Player explores, stops at each set fight's door, and hands it over. Random fights stay the Player's.

**Why.** The fights weren't planned: briefs from the books, then improvising at the door and changing one thing after
each loss. Luminari lost five fights in a row that way (beholders are immune to magic; our own brief said so). Each
run starts fresh, so knowledge has to live in one short doctrine and in shared tools, not in memory.

## The handoff

**The Player, at a set fight's door** (a fight in `darkqueen-fight-plans.md`, or any scripted fight it sees coming):
1. Save a door slot (full HP, spells in, no buffs cast) and copy it to
   `~/gbr/player_lab/handoff/<NN>_<fight>/door.QSV` (NN = the next free number).
2. Write `handoff/<NN>_<fight>/handoff.md`: where (area, level, square, facing), the plan row, the event's text and
   menu if seen, the party's state (HP, spells memorized, items readied), anything learned about the field.
3. Post on the board: `player → rematch · **set fight handoff NN: <fight>**` with the folder. Log
   `tools/progress.sh <game> handoff <area> NN`.
4. End the run, with the next opening post saying: "Wait for `handoff/NN_<fight>/result.md`; then load its save."
   (The Lead holds the Player lane until the result is in.)

**The Fight lane** takes the oldest open handoff and returns `handoff/NN_<fight>/after.QSV` (the save after the win,
or after the edit) and `result.md` (won / passed by edit, XP, items, statuses after, anything the Player must do
next, e.g. a cure, picking up dropped gear). Then the board: `rematch → player · handoff NN done`, and the Lead
releases the Player.

## The Fight lane's scope (Jeremy, 2026-12-23 10:48)

**The fighter only equips, prepares and fights**, at the door: ready weapons and items, swap gear between members,
memorize (rest at the door if the game allows it there), buffs, formation and order, equipment by edit (the rule's
allowance), then the fight. **Anything that needs the world goes back to the Player** as a **prep request**:
`handoff/NN_<fight>/prep.md` with a checklist (train X at Y, buy Z, fetch an item, rest somewhere safe, a side
area first), why each one matters for this fight, and the door to come back to. Board: `rematch → player · prep
request NN`; the Lead releases the Player for it. The Player does the list, saves a new door, and hands back as
`NN_<fight>` again with `prep-done.md`. One prep round per fight unless the fight shows something new.

**The Player arrives ready** so prep requests stay rare: before every handoff, the doctrine's door checklist (rested,
spells memorized per the plan row, ranged weapons readied, training done when possible).

## Each set fight, in order (Jeremy's six steps, plus lessons)

1. **Battlefield analysis:** the map, starts, walls and doorways, contacts, ranges, line of sight, what our area spells
   can hit without our own; **every enemy's stats** from the records (HP, AC, THAC0, attacks, specials, immunities,
   magic resistance, saves). Look at the field in your lab before planning (enter, look, reload).
2. **Failure analysis:** for a fight lost before, why, from the logs and screenshots. For a new fight: what in this
   field and these foes could beat us.
3. **Resource enumeration:** spells memorized and memorizable, items (ranged weapons, wands, scrolls, potions),
   readied or not; HP, AC, saves; rest, retreat, pre-fight menus.
4. **Missing resources:** levels and training due, skipped treasure, scrolls not yet read, shop items, knowledge
   lacking. Equipment by edit is allowed (say so on the board).
5. **Planning:** `handoff/NN_<fight>/plan.md`: checked against `fight-card.md` and `dqk-combat-doctrine.md`, a reason
   per choice, what we expect by round 2.
6. **The fight:** by hand, every turn (never QUICK); every enemy turn's text recorded; compare with the plan.
7. **Lessons:** into `darkqueen-lessons.md`; the doctrine updated when a lesson is general.

Two losses on a plan: a new plan from steps 1-5 once; then pass by edit (card 17) and say why on the board.
A loss = a member dead; petrified or 0 HP is not dead (card 17).

## The doctrine

`docs/strategy/dqk-combat-doctrine.md`: **one page**, read in full before every set fight, by both lanes. How to
fight in this engine's controls, the pre-fight checklist, one line per enemy type. The Fight lane keeps it short and
current; detail goes in `darkqueen-lessons.md`.

## Tools

Shared, not copied per run: the Fight lane keeps its tools in `tools/original_player/dqk/` (git) and its lab
`~/gbr/player_lab/rm1/` (display :98). The Coach builds the shared fight tool (MANUAL aim, status check, turn log)
after the DQK item writer. Never the Player's DOSBox (:96), slots or folders.
