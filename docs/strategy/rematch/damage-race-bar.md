# The damage race's bar (Rematch 12, 2026-12-23 16:11)

`tools/original_player/dqk/dqrace.py` run on HELP BIRD (Gateway; the party from the door saves through the lab's
`rm1/sheets/hbrace.py`, the foes from the HELP BIRD sheets) and on the Luminari set fights from each fight's door
save, the foes from `dqmon.py` (the manual: `docs/strategy/darkqueen-monsters.md`). Outcomes: `docs/progress/darkqueen.tsv`.

| Fight (door save) | Foes | Verdict | Outcome | Match |
|---|---|---|---|---|
| HELP BIRD, the plan (gw265_star; the fixed door) | 2 mounds, 3 snakes | should win: snakes to 2 Fireballs in round 1, mounds dead by round 5 on 8 MMs + melee, nobody down | the Lead's hand result: should win, ~4 rounds | yes |
| HELP BIRD, melee only (gw265_star, `--no-spells`) | same | should lose (our melee 3.8 a round on a mound) | lost 9 times this way | yes |
| L3 web (dq_E_L2_500, `--no-area`) | 12 whisper spiders | should lose (poison, save at -2 or die) | lost twice (AXEL dead in the surprise round) | yes |
| L3 camp horde (dq_H_L3rested501, `--no-area`) | 9 enormous spiders, 9 huge bats (count uncertain) | should lose | lost twice | yes |
| L6 (dq_G_L6arr502) | 4 ettins, 5 two-headed trolls (split uncertain; 9 in all) | should win | won, nobody dead | yes |
| L7 beholder war (dq_F_L7war_door503) | 4 beholders, 4 umber hulks, 4 gorgons | should lose | lost (try 1 won with five at 0) | yes |
| L8 fire elementals (dq_G_L8fire_door505) | 15 fire elementals | **should win** | **lost 3 times** | **no** |
| L9 gorgon patrol (dq_G_L9door508) | 8 gorgons, 1 beholder | should lose (2 down) | lost 3 times | yes |
| L10 iron golems (dq_J_L10golems_door511) | 7 iron golems | **should win** (14 rounds, 512 taken, cures kept all up) | **lost twice** (a member killed by round 3) | **no** |
| L42 2nd Deep horde (dq_F_L42door514) | 12 greater otyughs, 4 purple worms, 17 boring beetles | should lose | lost twice; won by plan 6 (mages out of reach, clerics cure the mages first) | yes |
| L47 hydras (dq_I_L47door517) | 7 hydras | should win | won by play (try 2), nobody dead | yes |

**Why the two misses (the model, not the party):** both are long fights against heavy hitters (fire elemental 3d8,
iron golem 4d10). The race spreads their damage evenly over our front and spends the cure pool at will; in the game
each foe picks a member, a golem's 22 a hit lands on one man, and a cleric must reach and spend a round. The race
keeps everyone up where the game kills one by round 3. L8 also had the field against it (15 at range 8-17 then
boxing the party in) and Spiritual Hammer did 0 (immune under +2). **Next:** concentrate their damage (each foe on
the nearest front member, the lowest AC first), cures by a cleric's round at range 1, and a "first member down"
round in the verdict; then rerun this table.

**Assumptions to check (each one names its source):** a beholder takes out half a member a round (L9 try 1);
save-or-die by the member's own poison save (dqsheet's +139); Fireball's save half on 50%; blasts on up to 3 of a
group (`--area`), none where the field mixes foes with us (`--no-area`: the web, the horde, as their reports say).
