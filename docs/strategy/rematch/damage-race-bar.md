# The damage race's bar (Rematch 12, 2026-12-23 16:11; race v2, Rematch 13, 17:20)

`tools/original_player/dqk/dqrace.py` run on HELP BIRD (Gateway; the party from the door saves through the lab's
`rm1/sheets/hbrace.py`, the foes from the HELP BIRD sheets) and on the Luminari set fights from each fight's door
save, the foes from `dqmon.py` (the manual: `docs/strategy/darkqueen-monsters.md`). Outcomes: `docs/progress/darkqueen.tsv`.
Every row's command is in `tools/original_player/dqk/racebar.sh` (`DQ_ROOT=~/gbr/player_lab/rm1/dqroot`; the door
saves are the Players' `p5xx/saves/`, read only).

**Race v2 (Rematch 13):** each foe hits one member (our front, the lowest AC first, up to 8 on one man, then the
next); a cure is a cleric's round, from its own memorized cures, at range 1 (the front clerics can't reach the mages
at the back); a member at 0 is down for the fight; the verdict gives the round the first member goes down. Beholder
rays keep v1's rule (not melee: half a member a round, the strongest front member).

| Fight (door save) | Foes | v1 verdict | **v2 verdict** (first member down) | Outcome | Match |
|---|---|---|---|---|---|
| HELP BIRD, the plan (gw265_star; the fixed door) | 2 mounds, 3 snakes | should win | **should win** (none; 5 rounds, 38 taken) | the Lead's hand result, then **Jeremy's play: won on the first try, nobody lost** | **yes (by play)** |
| HELP BIRD, melee only (gw265_star, `--no-spells`) | same | should lose | **should lose** (round 6) | lost 9 times this way | yes |
| L3 web (dq_E_L2_500, `--no-area`) | 12 whisper spiders | should lose | **should lose** (round 2) | lost twice (AXEL dead in the surprise round) | yes |
| L3 camp horde (dq_H_L3healed501, `--no-area`; v1 ran L3rested501, past the horde) | 9 enormous spiders, 9 huge bats (count uncertain) | should lose | **should lose** (round 2) | lost twice | yes |
| L6 (dq_G_L6arr502) | 4 ettins, 5 two-headed trolls (split uncertain; 9 in all) | should win | **should win** (none; 3 rounds) | won, nobody dead | yes |
| L7 beholder war (dq_F_L7war_door503) | 4 beholders, 4 umber hulks, 4 gorgons | should lose | **should lose** (round 1) | lost (try 1 won with five at 0) | yes |
| L8 fire elementals (dq_G_L8fire_door505, **`--area 1`**) | 15 fire elementals | should win | **should lose** (round 5) | lost 3 times (BAND down about round 6) | **yes** |
| L9 gorgon patrol (dq_G_L9door508) | 8 gorgons, 1 beholder | should lose | **should lose** (round 2) | lost 3 times | yes |
| L10 iron golems (dq_J_L10golems_door511) | 7 iron golems | should win | **should lose** (round 5: SIR, then BOO round 8) | lost twice (a member killed by round 3) | **yes** |
| L42 2nd Deep horde (dq_F_L42door514) | 12 greater otyughs, 4 purple worms, 17 boring beetles | should lose | **should lose** (round 2) | lost twice; won by plan 6 (mages out of reach, clerics cure the mages first) | yes |
| L47 hydras (dq_I_L47door517) | 7 hydras | should win | **should win** (none; 3 rounds) | won by play (try 2), nobody dead | yes |

**11 of 11 match.** **The first call checked by a human player:** HELP BIRD with the plan, should win; Jeremy played
it from the door save (slot H in his game, 2026-12-23, the Lead's 17:14 note) and won on the first try, nobody lost.
His plan: stick together, Magic Missiles on the mounds until dead, Snake Charm on the snakes as possible, check AIM
before casting.

**L10 (golems) under v2:** seven golems at 4d10 on SIR (AC -5, 45% a hit: ~69 a round on one man). The clerics' cures
(Heal, Cure Critical) hold him four rounds at the cost of both clerics' rounds, then he is down in round 5 and the
next man takes it; the mages do nothing (most magic). The game was harder still (a member killed by round 3): the
race's cures land before the blows, the game's cleric has to reach the man.

**L8 (fire elementals) needs `--area 1`, from the play reports:** concentrated damage alone leaves it should win
(at the default `--area 3` the two mages' Cones of Cold take three elementals a cast). The reports say the blasts
reached one or two: try 1 (Player 505) Ice Storms on one elemental each; try 2 (Player 506, `rm1/defeat_L8fire.md`)
Cone of Cold 25 to one ("the knot sits right on our front row, so the cone was aimed past AXEL at one elemental"),
Ice Storm ~7 to two. At `--area 1`: should lose, first member down in round 5, which is about when BAND went down in
try 2; at `--area 2` it is should win (12 rounds, nobody down). **The race can't see the field:** where the foes come
in one by one or pack onto our front row, set `--area` from the room (a lesson for the door saves' READMEs).

**Assumptions to check (each one names its source):** a beholder takes out half a member a round (L9 try 1);
save-or-die by the member's own poison save (dqsheet's +139); Fireball's save half on 50%; blasts on up to 3 of a
group (`--area`), none where the field mixes foes with us (`--no-area`: the web, the horde, as their reports say),
1 where they pack onto our front (L8); up to 8 foes on one member (the squares round him; large foes may take more
than one square: not modelled); the cleric cures before the foes strike, in reach (the game's cleric may have to
move: the race is kinder there).

## The fixed door saves (directive 3 (c), Rematch 13)

Each set fight's door save fixed by `dqsheet.py fix` (27 items identified, 6 scrolls to the mages who can SCRIBE them)
and `ready` in the game (sword and board: SIR AC -5 -> -9, AXEL -4 -> -7, read on VIEW), saved and loaded again in
rm1 (Jeremy's copies: `.lab/for-jeremy/saves/darkqueen-*`). The race on each, door then fixed:

| Fight | The door as it was | Fixed (sword and board) | Why it moves, or not |
|---|---|---|---|
| L3 web | should lose (round 2) | **should win** (7 rounds, nobody down) | half as many poisoned bites land at AC -9 / -7; the race can't see the surprise round that killed AXEL twice |
| L3 camp horde | should lose (round 2) | should lose (round 8) | the door's spells are spent by two fights (a rest brings the horde) |
| L7 beholder war | should lose (round 1) | should lose (round 1) | the rays (half a member a round each) don't care for armour |
| L8 fire elementals (`--area 1`) | should lose (round 5) | **should win** (19 rounds, nobody down, most cures spent) | the elementals hit a -9 / -7 front far less |
| L9 gorgon patrol | should lose (round 2) | should lose (round 2) | the beholder's rays, as L7 |
| L10 iron golems | should lose (round 5) | **should win** (21 rounds, nobody down, 424 of 816 HP and cures) | golems hit AC -9 a quarter of the time; **SIR's Long Sword +2 can't hurt them** (under +3): only AXEL's +4 does |

**Sword and board is the biggest single gain the race sees** on these doors: armour beats the lances' extra damage
wherever the foes win by melee. Where they win by rays (L7, L9) it changes nothing.
