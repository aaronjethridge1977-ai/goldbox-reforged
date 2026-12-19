# The Strategist's notebook (Jeremy, 2026-12-18: "The Strategist should probably make notes for himself")

Read this first in every Strategist run; add to it at the end. Short entries, newest first in each section.

## Rules confirmed (by game; with the source: *seen* in DOSBox / *code* / *book*)
- Treasures (Lead 11:08, *seen* by Player 334): **umber hulks: Hold Monster UNAFFECTED; the remorhaz: Stinking Cloud
  and holds UNAFFECTED** (magic resistance, likely). **Remove Fear is not in Treasures' cleric list** (Player 333).
- Treasures (Lead 23:19, *seen* by Player 326): **great margoyles are immune to Stinking Cloud**; **enemy mages out of
  sight of all of ours didn't act** (Port Llast's boarding: hold a walled pocket until the melee foes are dead).
- Treasures (Strategist 4, *book* + *code*): **there is no Flint NPC**: "Flint:" is the Treasures Cluebook's margin
  tip-giver; "don't let him join" means Redleg (Ruathym 16; Player 329, ECL1 32). savage-frontier.md 2e and 2g fixed.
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
- **Krynn (Champions), open at the first fights** (`champions.md`, `champions-fight-plans.md`; none seen yet):
  Sleep's HD budget for its 3x3 (who slept, first fight); whether camp spells cast on the overland carry into a
  town's gate fight (A1); MODIFY's maxima (elf DEX 19?) and HP; a robe screen at creation or not; the gods' "Special"
  spell rows (how many, from which level); the starting money and the mages' first spells (Read Magic free?);
  Solinari's cycle (record the phase and date at every set fight and long rest: main needs the lengths); whether an
  18/00 fighter can force the wizard-locked doors L19 and **O7 (the Dragonlance)** without Knock (White Robes can't
  learn it); the leadership roll for NPCs (krynn-party.md; not in the books).
- Silence 15': its reach and whether foes save (dump the foes' fx after it goes off).
- Does a wand fire for a member who lost CAST to a hit? (USE it the first time it happens.)
- Does Fireball's blast pass walls? (`fbaim.py` counts distance only; a wall between an aim and one of ours
  would make more aims safe, never fewer.) Ice Storm's reach in Treasures (count the squares it hits).
- Dispel Magic and the cures: instant or delayed (no casting-time line in 30 casts).
- Prayer: does it end when AMBER falls?

## My mistakes and lessons
- 2026-12-19 (Lead 09:28): **the Tower's award did NOT reach level 10** (MISSILE TOE 228,070 XP after Malchor; level 10
  needs 250,000). Plans section 5 assumed "a level's experience". Lesson: **check every level a plan counts on
  against the class's XP table and the member's XP at the time**; write the number, not "a level". (The Lead's two
  replans, Longsaddle's Big Star barn with Minor Globe and the Way Inn/Triboar/Yartar without it, were overtaken:
  Treasures was won by Player 348 on 2026-12-19 before this run.)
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
- 2026-12-19 (Strategist 4): Treasures won (Player 348); this run's plans are Champions' first stretch (none played).
- 2026-12-18, by 07:30: none of section 1-4's plans played yet (Player 313 started 07:10). Harpell's mansion (1d's
  outline) was won by Player 312 with a fresh planner's own plan (`p312/plan_harpell.md`): doorstep Prayer + Bless,
  MMs and blows on the casters in round 1, holds from round 2. None of ours down; the mage's Ice Storm cost two casts.
