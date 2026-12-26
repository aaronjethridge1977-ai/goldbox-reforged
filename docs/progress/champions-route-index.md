# Champions of Krynn: route index (the original's kept saves, nearest each open main-path area)

Player 654, 2026-12-26 (the Lead's item, board 08:31, second port). For each area of `completion.md`'s Champions table not
"checked" (A-S, 19 areas), the kept save of party A (Player 350-418's run, the game finished in 418) nearest its entrance,
and for the "partly" areas a save at the door of what main's notes leave open. **Saves:**
`~/gbr/goldbox-reforged/.lab/stuck/champions-route/<L>_<name>/` (the main checkout's `.lab`, git-ignored; each folder is
one slot as saved, `<L>` its letter: copy the folder's files into the game's `SAVE` and load slot `<L>`; the camp menu
comes up, BEGIN ADVENTURING walks). No new save was needed: every open area has one.

**How read** (*files*; script `player_lab/p654/idx.py`, its output `player_lab/p654/index.tsv`: all 338 kept Champions
saves in `player_lab/p350..p419/saves`, the first copy of each name). `SAVGAM<x>.DAT` (5,469 bytes): byte 0 the ECL file
(disk), the cells as words from byte 1 (`OriginalSave.cell_address`); **cell 0x49F2 (save byte 0x1E5) is the loaded
block**, as in Death Knights (matched on the known areas' saves first: 111 of 121 saves of runs 354-418 whose area is
known; the 10 others were in the outpost or on the overland); block 16 is the map of the lands, 17 the outposts. Bytes
0x1401-0x1403 x, y, facing x 2 (`game.json` "save": no script bytes, so the square follows the cells); 0x1406 the state
before the camp (4 the 3D view, 3 the map of the lands; 2 in saves made after a load, so not a guide). On the map of
the lands and in the outposts the square bytes hold the last 3D square, not the map's place. Members from
`CHRDAT<x><n>.SAV` (`content/champions/record.json`: HP 0x197, max 0x62, highest level 0xD6, status 0x188).

**Second look:** the saves marked *loaded* were loaded in DOSBox (:97, 2026-12-26 08:52-09:01, `player_lab/p654/look.sh
<folder>`: copies the folder into krroot/SAVE, p418/boot.py, the slot, BEGIN ADVENTURING, p418/where.py reads the live
block (DS 0x8846) and square): **all 20 showed the file's block, square and facing** (frames `player_lab/p654/<folder>.png`).
The rest are read from the file only.

Party: 6 (SIR LOIN, AXEL, BAND, BOO, LUNA, MOONSHINE) from the start, 8 with the two NPCs of the time (the kender and
Larcent in Throtl; later Skyla, Mysellia, Maya), 7 when one NPC was gone. MYSELLIA's status byte reads 4 in a few saves
(marked).

| Area | Block | Save (run) | Place | Party HP, n, levels | Keys to the area's first event / the open parts |
|---|---|---|---|---|---|
| A Throtl | ECL1.32 | `E_kr351_throtl_door_E` (p351, the map of the lands at Throtl's door); `F_kr351_gate_won_F` (p351), *loaded* | 7,15 N | 120/120, 6, 1-2 | F: just inside, after the gate fight. **Caramon (A13):** `I_kr356_a13_door_I` (p356, 5,10 E; 160/160, 8): E to 6,11 frees him, no fight |
| B Throtl Temple | ECL1.33 | `B_kr357_outpost_trained_B` (p357, the first outpost); `C_kr357_temple_b11_won_C` (p357), *loaded* | 8,6 E | 201/201, 8, 2-4 | from B: Right Up Up to Throtl, walk x=7 up to 7,6 ('THE KEY STARTS TO GLOW'), E onto 8,6 = B11 (the cleric's undead patrol, a fight); C is just after it |
| C Throtl Catacombs | ECL1.34 | `D_kr361_b10_door_D` (p361, temple 9,1 W); `E_kr361_c2_door_E` (p361), *loaded* | 0,0 E | 242/242, 8, 3-4 | from D: to 9,0, face N, step (B10, 'THE DARK, BEFOULED CATACOMBS') -> 0,0 E; C2 is the next step E (1,0) |
| D Gargath | ECL2.48 | `H_kr367_gargath_door_H` (p367, the map of the lands); `I_kr367_d1won_I` (p367), *loaded* | 8,15 N | 267/279, 8, 3-5 | I: after D1 at the first square; main's open part, the walk to the gate (7,15), starts here |
| E Gargath Keep | ECL2.49 | `I_kr373_g_rested` (p373, Gargath 4,0 W, after D15); `J_kr373_e1_won` (p373), *loaded* | 11,15 N | 225/239, 6, 3-5 | from I: face N at 4,0 and step (README Player 373); J after E1. **The black dragons (E18):** `G_e18_door` (p377, 0,14 N) |
| F Jelek | ECL2.50 | `F_outpost_trained` (p378, the second outpost); `E_f7_door` (p378), *loaded* | 10,15 E | 329/329, 8, 3-6 | Skyla joins at 2,15 (the entrance); E at F7's door. **[4CF8] (Mysellia's offer, RUMOR):** `H_safehouse_rested` (p379, the safehouse 15,3 S) |
| G Tomb of Sir Dargaard | ECL2.67 | `E_p382_tomb_door` (p382, the map of the lands); `D_p382_tomb_hf` (p382), *loaded* | 7,7 W | 351/351, 8, 4-6 | D: inside, honour and fear passed (money given, the +5 given up); the Test of Battle next |
| H Ogre Base | ECL3.99 | `A_ogre_entry` (p385), *loaded* | 15,8 W | 303/303, 6, 4-6 | the first square; H8's door `p385/saves/h8_door` 12,12 W |
| I Southern Outpost | ECL2.68 | `C_southout_arrive` (p392), *loaded* | 6,8 W | 380/380, 8, 3-7 | arrival (I4 the ragged man: LISTEN). **Open parts:** I11 `J_so_i11_door` (3,9 N), I22 `G_p395_I22_door` (12,6 S), Jadefang `J_p395_jade_door2` (3,7 N; a set fight, five tries in p395-396); I7 and I10 from p393's saves (`so_i10_door` 9,3, `so_i7_done` 1,10) |
| J Neraka City and Base | ECL2.64 | `A_outpost_door` (p388, the second outpost); `B_neraka_arrive` (p388), *loaded* | 15,7 W | 366/366, 8, 3-6 | from A: COMMANDANT, then Maya YES -> 15,7 W; 13,7 facing S through the wall (event 3), J5 at 13,8 |
| K Neraka Prison | ECL2.66 | `D_k_arrive` (p389), *loaded* | 8,0 S | 356/374, 8, 4-6 | from J7's stairs (8,14 S). **The Prison Lord:** `J_k_lord_door` (p391, 7,12 W; 7 members); the slaves (K23) not saved at |
| L Sanction Docks | ECL3.80 | `D_p397_rested_D` (p397, the second outpost); `E_p397_sanction_in_E` (p397), *loaded* | 10,0 S | 411/414, 8, 4-7 | E: the first square |
| M Temple of Huerzyd | ECL3.81 | `G_p399_huerzyd_in_G` (p399), *loaded* | 0,2 E | 409/414, 8, 4-7 | the first square (M3 scrolls next); the M4 door 12,2 (`p399/saves/p399_m4_door_H`) |
| N Shadowpeople's Tunnel | ECL3.81 (the caves, y >= 10) | `F_f_m13` (p401, 11,8 E, before the tunnel); `G_g_restroom` (p401), *loaded* | 8,12 N | 414/414, 8, 4-7 | from F: row 0 W to 13,0 (the spectral entryway), W into the wall -> 15,15 (mobats); G is inside, at the safe rest (event 25) |
| O Temple of Duerghast | ECL3.82 | `I_i_duerghast` (p401), *loaded* | 15,0 W | 399/414, 8, 4-7 | entered from Huerzyd 0,10 W. **Open parts:** the Dragonlance O7 `I_o7_door_11_12` (11,12 E), Skyla O10 `G_skyla_door_9_3` (9,3 S), the arena O16 `G_o16_door` (2,3 N), O18 `J_o18_door_2_7_buffed` (2,7 S, buffed) |
| P Citadel | ECL3.96 | `I_o18_won_dragonback` (p409, after O18: the square bytes stale); `H_p_courtyard_landed` (p409), *loaded* | 6,14 N | 442/460, 8, 4-8 | H: landed in the courtyard; the main tower's door 6,13 (`p409/saves/p_tower_door_6_13`) |
| Q Second Citadel | ECL3.96 (same map; events 23-26) | `D_q_crash_courtyard` (p411), *loaded* | 7,7 W | 295/460, 8, 4-8 | D: the arrival after P20b and the crash (not healed); C `C_q_12_1_stair` (12,1 E, the stair down to the east side); Q9 `F_q9_door_2_7` (2,7 E) |
| R Kernen Square | ECL3.97 | `C_r_arrive_12_13` (p412), *loaded*; `D_rested` (p413, same square rested) | 12,13 W | 302/452 (C), 453/460 (D), 8 | arrival by Q8's dragons; the gate R2 at 6,9 N (p413 `gate_door`) |
| S Kernen Base | ECL3.98 | `J_base_door` (p414, Kernen 6,9 S), *loaded*; `F_s1_won` (p414), *loaded* | 6,7 N | 418/466, 8, 4-8 | J: at the base door (7 members); F after S1 (aurak + 4 sivaks). **S5, S6 and the end:** `G_s5_doorstep_buffed` (p418, 4,6 S, 466/466); S6 (three huge reds) comes straight after S5 |

**Note for the lanes:** this follows completion.md's rows as of 2026-12-24. These saves reach the squares with the real
state (flags, party, items, NPCs) instead of pokes. The side places (the outposts' halls, the overland's random fights)
are not indexed; `player_lab/p654/index.tsv` lists every kept save with its block and square for anything else.
