# The Strategist's notebook (Jeremy, 2026-12-18: "The Strategist should probably make notes for himself")

Read this first in every Strategist run; add to it at the end. Short entries, newest first in each section.

## Rules confirmed (by game; with the source: *seen* in DOSBox / *code* / *book*)
- Treasures (Strategist 2, 2026-12-18): **camp Prayer and Bless carry into a fight** started by INVESTIGATE on the
  next square: fx 49 and 1 on all seven at round 1 (Harpell's, `p312/harpell_foes.txt` vs `harpell_foes2.txt`).
  One fight; a second confirms which number is Prayer.
- Treasures: **a member hit before his turn keeps USE** on the menu (no CAST): ANNA, Harpell's round 1,
  `p312/harpell_scr.log` 07:17:14.
- Treasures: **Stinking Cloud's reach fits dx²+dy² ≤ 10 from the caster**: from (28,14) (27,11) yes, (26,11) no;
  from (29,14) (28,11) yes (Legson's tries 1-2). Two observations, one formula: use it until a miss says otherwise.
- Treasures: delayed casts (the tool's "casting time" line): Hold Person, Fireball, Spiritual Hammer, Prayer,
  Bless, Ice Storm, Hold Monsters, Silence. Instant: Magic Missile, Stinking Cloud.
- Treasures: the Hosttower **mage** (MU8, 30 HP, AC 5) casts Ice Storm in round 1: an area caster like the sorceress.

## Rules still open (and how the Player can check them at the door)
- Silence 15': its reach and whether foes save (dump the foes' fx after it goes off).
- Does a wand fire for a member who lost CAST to a hit? (USE it the first time it happens.)
- Does Fireball's blast pass walls? (`fbaim.py` counts distance only; a wall between an aim and one of ours
  would make more aims safe, never fewer.) Ice Storm's reach in Treasures (count the squares it hits).
- Dispel Magic and the cures: instant or delayed (no casting-time line in 30 casts).
- Prayer: does it end when AMBER falls?

## My mistakes and lessons
- 2026-12-18 (Strategist 2 on Strategist 1's 1a): **the ettin room's two clouds were aimed out of reach** ((24,11)
  and (26,11) from (28,14)/(29,14)), though Legson's tries had already shown (26,11) out of reach from (28,14).
  Lesson: every aim in a plan is checked against the reach already seen, not only against the blast.
- 2026-12-18 (Strategist 2): **"the knots are in contact" was the reason for no Fireball in four plans; the blast's
  squares found a safe aim in every one** (the ettin room (23,11), Legson's (23,11), the ranch house (31,15)/(32,14),
  Triboar's east knot (28,16): an empty square on the knot's far side each time). Lesson: run `fbaim.py`
  (`~/gbr/strat_lab/`) on every field before writing a round 1; then list the blast's squares nobody steps into
  (Strategist 1's Legson's plan walked SIULAJIA into the blast at (25,13)).
- 2026-12-18 (Jeremy, through the Lead): **Legson's ranch, 1b: I ruled out Fireball because the Kraken masters touch
  our front row.** Worked out exactly (dx²+dy² ≤ 10 from the aim), a Fireball at the empty square (23,11) catches
  Banites J, H, G, F and KMs D, B and none of ours; two kill all four Banites even on saves (22 HP; 9d6). Lesson:
  for every area spell, draw the blast on the field and search the aim squares, empty ones included, before
  ruling it out. A hit on a caster before his turn stops his cast: an area spell on a caster knot is the cheapest
  way to stop several at once.

## How my plans went (fight, plan section, result, why)
- 2026-12-18, by 07:30: none of section 1-4's plans played yet (Player 313 started 07:10). Harpell's mansion (1d's
  outline) was won by Player 312 with a fresh planner's own plan (`p312/plan_harpell.md`): doorstep Prayer + Bless,
  MMs and blows on the casters in round 1, holds from round 2. None of ours down; the mage's Ice Storm cost two casts.
