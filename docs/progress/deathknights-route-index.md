# Death Knights of Krynn: route index (the original's kept saves, nearest each open main-path area)

Player 653, 2026-12-26 (the Lead's item, board 08:31). For each area of `completion.md`'s Death Knights table not
"checked", the kept save of party A (Player 419-468's run, the game finished in 468) nearest its entrance. **Saves:**
`~/gbr/goldbox-reforged/.lab/stuck/deathknights-route/<name>/` (the main checkout's `.lab`, git-ignored; each folder is
one slot as saved, its own letter = the name's first letter: copy the folder's files into the game's `SAVE` and load that
letter). No new save was needed: every open area has one.

**How read** (*files*, the save readers; script `player_lab/p653/look.sh`, index `/tmp`-built from all 187 kept DKK
saves in `player_lab/p419..p468/saves`): `SAVGAM<x>.PTY` byte 0 the ECL file (disk), **byte 0xF3 = cell 0x49F2 the
loaded block**, byte 0xC6 = cell 0x49C5 the area left from (17 = the map of the lands), 0xA01 x, y, facing x 2, 0xA06
the view (4 the 3D view, 3 the map of the lands). Members from `CHRDAT<x><n>.GAM` (record.json: HP 0xD6, max 0x28,
highest level 0x30, status 0xC7). Map-of-the-lands saves: 0xA01 holds the last 3D square, not the map's place (the
place is from the run's log). **Second look:** the saves marked *loaded* were loaded in DOSBox (:97, 2026-12-26
08:38-08:45) and the walking screen showed the same square and facing (frames beside the saves, `<name>.png`); the
rest are read from the file only.

Party at all of these: 7 (AXEL, DURFEY, SIR LOIN, BOO, LUNA, MOONSHINE, BAND), none with a status; levels 8-12 (column).

| Area (completion.md) | Block | Save (run) | Place | Party HP, levels | Keys to the area's first event / notes |
|---|---|---|---|---|---|
| D Vingaard Keep, the pages after the hiding man | ECL1.33 | `C_sebas_met` (p433), *loaded* | 12,11 S | 482/482, 8-9 (6 members, before DURFEY) | just after Sebas' hideout (the hiding man) and his talk; `A_sebas_pitmap` (p441, same square, 7 members) is the return visit with the Dragon Pit map |
| L Dragon Pit | ECL2.50 | `D_pit_13_2` (p442), *loaded* | 13,2 W | 579/579, 8-12 | the first save in the pit (the run entered from the map's 5,2); the wights at 11,0 next (`E_pit_10_0_door` at their door) |
| C Kalaman (again) | ECL1.32 | `D_kalaman_gate` (p449), *loaded* | 6,15 N | 604/604, 9-12 | at the gate, before Daine and Ariela (`E_daine_door` 15,4 N: Daine's house, Ariela's aides) |
| M Cerberus | ECL3.80 | `G_ov_wights452` (p452), *loaded*; `H_cerb_inn453` (p453), *loaded* | map of the lands after the wights at 24,2; Cerberus 11,5 E (the inn) | 598/604, 9-12 | the run entered Cerberus from the map's 23,4; no save at Cerberus' first square |
| N Graveyard | ECL2.64 | `I_grave_in454` (p454), *loaded* | 8,15 N | 598/604, 9-12 | the first square; the funeral fight next (`J_grave_funeral454` 7,3 N) |
| M Cerberus (again: the siege) | ECL3.80 | `F_wards_done455` (graveyard 8,13 E), *loaded*; `G_townhall455` (p455) | 7,4 N | 509/604 (F), 604/604 (G) | F: the four wards done, before going back to Cerberus; G: after the zombie giants at the town hall, the raid next; the fortune teller's tent `I_tent_door455` 15,14 S |
| O Dulcimer | ECL3.81 | `C_dulc_door457` (map of the lands), `D_card_door457` (13,0 E) | - | 604/604 | the card game's door; the lich `A_lich_door458` 6,0 W |
| P Voice Wood | ECL3.82 | `C_voice_gate458` (Dulcimer 15,8 E), `D_voice_in458` (0,8 E) | - | 604/604 | D: the first square in the wood; fight 8 at 7,7 (`F_f8door459`) |
| Q Dargaard Keep, first floor | ECL3.96 | `C_dk_door460` (p460) | 8,14 N | 604/604 | after Kalaman's sales (`A_kalaman_sold460`) and the map (`B_ov_rested460`); the ambush at 8,13 is one step N |
| R Dargaard Keep, second floor | ECL3.97 | `I_stairs_rested460` (floor 1, 14,0 N), `A_arr_won461` (8,1 W) | - | 613/613, 9-11 | A: after the arrival fight (4 spectres + vampire mage); no save before it on floor 2 |
| S Dargaard Keep, third floor | ECL3.98 | `I_stairs3_door464` (floor 2, 7,14 E), `J_floor3_arr464` (8,14 W) | - | 613/613 | J: the arrival square; the weretigers at 3,13 next |

**Note for the lanes:** this follows completion.md's rows as of 2026-12-24; `docs/death-knights-changes.md` shows Combat
231-237 has since compared much of L, M, N, Q, R, S and Kalaman again from slot H with memory pokes. These saves reach
the same squares with the real state (flags, party, items) instead of pokes. The side areas (E-I, T-X) are not indexed.
