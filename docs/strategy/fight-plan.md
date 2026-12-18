# Planning a set fight (Jeremy, 2026-12-18: "We're going to go with your proposals")

The Player executes well and plans badly at the end of a crowded run. So every set fight is planned by a **fresh
sub-agent** (the Agent tool, a new context, nothing else to do), not in the Player's own context.

**When:** before the first try at any set fight (a fight the Cluebook or the map marks: a named room, a boss, a
crystal battle, a fight that has beaten us once), and after any loss.

**What the Player gives the planner** (files, not summaries): `docs/strategy/fight-card.md`; the foes' records from
memory at the fight's start (class, level, HP, AC, attacks, spells, magic resistance, immunities); the field (map
with every figure's square); the party sheet (HP, AC, level, every memorized spell, every item with charges); the
Cluebook's text for the fight; any earlier loss's enemy turns.

**What the planner returns** (`~/gbr/player_lab/p<run>/plan_<fight>.md`, about a page):
1. The deadliest foes, by their records, and why.
2. The start: keep it, or change it (fall back, which squares).
3. Doorstep buffs and memorization changes (rest and re-memorize if the fight needs it).
4. Round 1, member by member: action, target or aim square, and why it goes off in time.
5. Rounds 2+: the rules to follow (the Hold rule, mop-up, cures).
6. The card's checklist: each line, applies or not.
7. The round-1 condition; missed, restart.

**Then:** the Player posts the plan's path on the board (`player → Lead · plan check · <fight>`), and plays it.
The Lead checks it against the card when the event arrives and answers at once; a Lead correction stops the next
try, not the current one. After two losses with the planner's plans, card 17 (stop and report).

**When Jeremy plays a fight** himself, the Lead records what he did (from his notes or recording) and puts the
general part on the card.
