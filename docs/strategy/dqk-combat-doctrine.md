# DQK combat doctrine (the Fight lane; one page; read in full before every set fight, both lanes)

Drafted by Rematch 6 (2026-12-23) from `darkqueen-lessons.md` and `rematch/beholders.md` step 6. Detail and sources
live there and in `darkqueen-fight-plans.md` (its foe table); this page stays one page. The fight card wins over it.

## Controls (this engine, DOSBox; *seen*)
- **MOVE / ATTACK:** keypad steps (kp1-kp9); **Esc undoes the move**; **d is DONE** (menu back). At the menu **e is END**
  (it ends the turn where the member stands: never press it beside a foe you meant to leave).
- **AIM:** n/p walk the target list (only targets in range and sight; RANGE shown); **t** takes the target; AIM MANUAL for
  an empty square (area spells, a beholder not in the list). Aim before every area spell (card 8).
- **READY in combat** through VIEW ITEMS costs no turn (swap lance <-> bow freely). **Staff slings are two-handed**
  (shield and mace off: AC drops 2-3); the **Dart of Hornet's Nest readies alone** (not with plain darts).
- **A missile can't fire with a foe touching the shooter** (no TARGET at any range): step off first, or melee.
- **A delayed spell aims when it goes off, not when it begins:** CAST shows BEGINS CASTING and the turn passes;
  the SPELL: aim opens later, during another member's turn. **A spell's aim list can start with the caster or an ally
  as a TARGET:** read the name before t (Rematch 6: an MM killed MOONSHINE herself). Spell aims show no RANGE.
- **Never QUICK in a set fight** (random fights: card 19). Every turn by hand; read each enemy turn's text (the log is the evidence, card 15).
- Lab saves: `selm.sh NAME` selects at camp only; `dqpos.sh` SAVES OVER slot I.

## Pre-fight checklist (at the door; the Player arrives with 1-6 done)
1. Rested, every spell memorized per the plan row; HP full. Door saved in its own slot.
2. Each fighter's best weapon readied (+3 or better where the foe needs it); **a missile weapon on every member who can
   use one** (bows SIR/AXEL, slings BAND/BOO, darts LUNA/MOONSHINE), carried for a swap.
3. Wands and the Necklace on whoever acts early; identified items readied (bracers, cloaks, rings).
4. Coins dropped or pooled: 800 steel takes a cleric from move 9 to 3.
5. Training done if due (a town), scrolls read or carried by a caster who can use them.
6. Foes' records read (HP, AC, immunities, MR, specials); the deadliest named before round 1 (card 16).
7. Buffs last, counting steps: Prayer, Bless, PfE; Resist Fire/Minor Globe per foe. **A scripted transition (a fall,
   a teleport) may strip them:** check one buff on VIEW after it the first time.
8. Read the start before round 1 (card 9): who is beside what, who can see whom.

## Round habits
- Round 1: what goes off at once (MM, Stinking Cloud, wands, Necklace) when foes act before our delayed casts.
- **Holds on the deadliest first** (card 6); a held or HELPLESS foe dies to one blow or one missile: finish them.
- Mages cast from a square no foe reaches this round; a mage hit before her turn loses CAST: DELAY her only if she can
  step out of reach, else MM or a wand (instant).
- Fireball: dx²+dy² ≤ 10 from the aim indoors; find the empty aim square that misses ours (card 3).
- After the fight: VIEW each member's STATUS (0 HP hides DEAD, GONE, PETRIFIED).

## Foes (one line each; the full table is darkqueen-fight-plans.md §foes)
- **Beholders:** immune to spells; rays (FEAR every round, CAUSE SERIOUS, DEATH, FLESH TO STONE, DISINTEGRATE) reach
  ~9-10, as far as a bow: **range doesn't protect; only being out of its sight does.** Weapons only; fighters on it,
  everyone else out of its line. It closes to melee by round ~5. No Remove Fear in DQK: Dispel Magic is the only cure.
  **One loss** -> pass by edit (card 17, Jeremy 2026-12-23 13:56; L7, L9 were passed after two).
- **Gorgons:** petrifying breath; take spells: MM (23-34 a cast vs 36 HP), Hold Monsters; then missiles/blows on the held.
- **Purple worms:** swallow, poison sting; no magic defence: Hold Monsters, then gang.
- **Otyughs (greater):** many blows, disease; large (2x2): Fireball, Cone, Hold Monsters, gang.
- **Boring beetles:** weak (23 HP), many: Fireball knots, blows.
- **Umber hulks:** gaze holds; Hold Monster fails: Fireball, Cone, MM, melee.
- **Iron golems:** +3 weapons only; fire heals; Lightning slows. **Fire minions:** Cone (double); no Fireball.
- **Dark/Thenol wizards:** DBF at the first chance: spread; MM and arrows first (card 5); 5th+ spells pass a Globe.
- **Auraks:** explode after the 2nd death: step away. **Enchanted bozaks:** Fire Shield (cold); Cone or DBF.
- **Undead drainers:** a drain = a reload; Prayer + Bless + PfE first; MM, Flame Strike on casters.
- **Dragons:** breath = its HP: spread, Hold Monsters, the lance; Resist Fire on red.
