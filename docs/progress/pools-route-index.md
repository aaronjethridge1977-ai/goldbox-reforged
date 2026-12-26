# Pools of Darkness: route index (the original's kept saves, nearest each area)

Player 655, 2026-12-26 (the Lead's item, board 08:31, third port). For each of `completion.md`'s 26 Pools areas, the
kept save of party A (Players 163-237 and 645-651's run, the game finished in 651) nearest its entrance, and door saves
for the set fights and the parts main's notes leave open. **Saves:** `~/gbr/goldbox-reforged/.lab/stuck/pools-route/H_<name>/`
(the main checkout's `.lab`, git-ignored; each folder one slot as saved, all slot **H**: copy the folder's files into the
game's `SAVE` and load slot H; BEGIN ADVENTURING walks, the code word takes any word in GOG's copy). No new save was
needed: every area has one. Some folders hold a stale `CHRDATH<n>` beyond the member count (the game reads the count).

**How read** (*files*; `player_lab/p655/pidx.py`, output `player_lab/p655/pools_index.tsv`: all 646 kept Pools saves in
`player_lab/.lab/player/saves/pools/`). `SAVGAM<x>.PTY` (1,364 bytes, `game.json` "save" byte_bank: bank 0 at file
offset A - 1): **file byte 0x15 (bank 0's 0x16) is the loaded script block**, byte 0x12 (0x13) the map id; they differ
where a script runs on another block's map (54 on 50, 71 on 68, 38 on 36, 73 on 65, 26 on 19, 51 on 52, 80 on 83).
0x400-0x402 x, y, facing x 2; 0x40B the member count; 0x23 (0x24) the map pane, 1 = the area map, with the party's
cell at 0x24/0x25 (written `ov x,y`); on the area map the square bytes hold the last 3D square. Block 0 in a save
made before BEGIN ADVENTURING (a new game: the load runs block 16). Members from `CHRDATH<n>.SAV` (`record.json`'s
Pools column: HP 0x1FC, max 0xB2, highest level 0x138, status 0x1ED).

**Second look** (*seen*): 34 saves marked *loaded* were loaded in DOSBox (:97, 2026-12-26 09:13-09:30,
`player_lab/p655/look.sh <folder>`: copies the folder into pdroot/SAVE, `p237/boot.py H`, reads the live script id
DS:0xC580, the square and the area (geo, map); frames `player_lab/p655/<folder>.png`). **All 34 showed the file's
block, map and square** (the overland ones at the walking menu MOVE ENCAMP; Limbo's `p169zd` opens on Elminster's
READY TRADE DROP JOIN EXIT; `p163a_start`, block 0, came up in block 16 after boot.py's Returns through Rolf's welcome
at 3,6 W). The rest are read from the file only.

Party: six (KELVAN, GARRET, NESSA, TOMAS, ALWYN, HALDOR) from the import, seven with an NPC of the time (Vala, then
others). Levels 14-15 at the start, 25-29 at the end.

| # Area | Block (map) | Save | Place | Party HP, n, levels | Notes; door saves for the open parts |
|---|---|---|---|---|---|
| 1 Phlan | 16 (16) | `H_p163a_start` (block 0, party menu), *loaded*; `H_p163c_phlan_rested`, *loaded* | 12,12 S | 525/525, 6, 14-15 | main's open parts: **Kuto's gate** `H_p164b_kuto_gate` (16 on map 17, 1,4 W); the shops, inns' insides and the gate's dragons: from `p163c` (no separate save) |
| 2 Limbo | 18 | `H_p169zd_limbo_trained` (first arrival, after Thorne's gate), *loaded* | 7,0 W | 578/579, 6, 17-20 | later visits: `H_p175g_limbo_ready` (8,4 W), `H_p230_buffed` (4,12 E, before Dark Phlan) |
| 3 The Realms' overland minis | 17 (17/18) | `H_p164c_hulburg` (ov 26,6), *loaded* | area map | 525/525, 6, 14-15 | Hulburg's wights and bulettes on the first crossing; later overland: `H_p194_realms` (ov 1,6), `H_p225_realm` (ov 5,12) |
| 4 Taydome's Keep (Thar) | 22 | `H_p164f_thar_rested` (overland ov 22,1, at the door); `H_p164g_thar_hall_won`, *loaded* | 7,15 N | 315/525, 6, 14-15 (member 6 status 4) | `p164g` just after the hall's first fight |
| 5 Vala's cave | 37 | `H_p166a_vala_entrance`, *loaded* | 0,8 E | 441/525, 6, 14-15 | the breach (Vaasa's set fight): `H_p166r_breach_door_trained_buffed` (13,8 E) |
| 6 The Temple of Tyr | 50, 54 (50) | `H_p167c_tyr_door_buffed`, *loaded* | 3,7 N | 683/686, 7, 15-18 | block 54 after the ritual: `H_p167e_tyr_ritual_done` (12,10 N), *loaded* |
| 7 The Hill Giant Steading | 21 | `H_p166m_steading_trained`, *loaded* | 6,8 W | 518/538, 6, 15-16 | the Shaman's door `H_p167n_steading_shaman_door` (12,1 E); after it `H_p168a_nessa_ring4` |
| 8 The Fire Giant Cave | 32 | `H_p168b_cave_entry`, *loaded* | 3,15 N | 558/558, 6, 16-18 | Ungleow's door `H_p168j_ungleow_door` (2,4 S) |
| 9 The Dragons' Aerie | 33 | `H_p168w_aerie_door_buffed` (overland ov 6,0); `H_p168x_aerie_gate_won`, *loaded* | 8,15 N | 444/569, 6, 17-19 | the dracolich's door `H_p169za_dracolich_buffed` (8,2 N) |
| 10 Thorne's Cave | 34 | `H_p169zc_before_gate` (33, 8,1 N); `H_p170b_arrival_won`, *loaded* | 1,13 S | 337/579, 6, 17-20 | Thorne's door `H_p170t_thorne_buffed` (4,6 S, 7 members) |
| 11 Zhentil Keep | 19 | `H_p171a_zk_inside`, *loaded* (and the first look) | 8,15 N | 589/589, 6, 18-21 | |
| 12 Manshoon's Tower | 48 | `H_p171c_tower_court`, *loaded* | 1,11 E | 589/589, 6, 18-21 | |
| 13 The Descent | 35 | `H_p172s_depths_door` (48, 3,8 W); `H_p172s_wagon_door`, *loaded* | 1,1 E | 581/594, 6, 18-21 | |
| 14 Silk and the slave pens | 68, 71 (68) | `H_p172s_68_door` (35, 7,15 E); `H_p172s_silk`, *loaded* | 7,13 W | 690/690, 7, 18-21 | block 71 (guards, the lab, the vials): `H_p172s_71_guards_door` (14,13 E), *loaded* |
| 15 Kalistes' Temple | 69 | `H_p173_69in`, *loaded* | 0,0 E | 570/594, 6, 18-21 | |
| 16 The Web Dimension's minis | 83, 80 (83) | `H_p175g_limbo_ready` (18); `H_p175h_web_arrival`, *loaded* | 8,4 N | 607/607, 6, 19-22 | the Web's area map, block 80: `H_p176h_rested80` (ov 18,4), *loaded* |
| 17 The Testing Ground | 81 | `H_p176l_tg_arrival`, *loaded* | 5,15 N | 686/720, 7, 12-22 | |
| 18 Kalistes' Parlor | 82 | `H_p177_parlor_wall` (83, 0,4 E: TRY TO ENTER); `H_p178_foyer`, *loaded* | 7,15 N | 720/720, 7, 12-22 | Kalistes' door `H_p190_orderdoor` (82 on map 84, 3,6 W) |
| 19 Myth Drannor | 66 | `H_p194_md_door`, *loaded* | 15,4 W | 733/733, 7, 11-25 | |
| 20 The Tower of Marcus | 70, 67 | `H_p196_tower_door`, *loaded* | 4,15 N | 643/643, 6, 21-25 | the upper levels, block 67: `H_p204_l9` (1,0 W), *loaded*; Marcus' door `H_p207_mdoor` (2,13 W) |
| 21 Moander's minis | 52, 51 (52) | `H_p209_ear`, *loaded* | 15,5 W | 656/656, 6, 22-26 | Moander's area map, block 51: `H_p210_patrol_won` (ov 8,4), *loaded* |
| 22 Moander's heart | 53 | `H_p221_walldoor` (52, 8,4 S); `H_p221_heart`, *loaded* | 2,15 N | 669/669, 6, 23-27 | Tanetal and the Talisman: `H_p224_talisdoor2` (5,11 S) |
| 23 Mulmaster | 26 (19) | `H_p225_mulgate` (overland ov 31,11); `H_p225_inn`, *loaded* | 13,5 N | 682/682, 6, 24-28 | |
| 24 The Cave of the Beholder | 36, 38 (36) | `H_p225_cave`, *loaded* | 0,0 E | 624/682, 6, 24-28 | Arcam's duel `H_p228_dueldoor` (13,13 N); the halls (block 38) `H_p229_hallsdoor` (7,11 N); the Pool's door `H_p229_pooldoor` (38, 4,12 E), *loaded* |
| 25 Dark Phlan | 64 | `H_p230_buffed` (Limbo 4,12 E); `H_p230_arrwon`, *loaded* | 13,0 W | 694/694, 6, 25-29 | the Iron Wall `H_p231_walldoor` (15,12 W) |
| 26 The Palace of Gothmenes | 65, 73 (65) | `H_p232_ante`, *loaded* | 0,0 E | 694/694, 6, 25-29 | Mahasvad's door `H_p234_mahdoor` (6,0 W); block 73 `H_p236_rc73` (5,0 N), *loaded*; the finale's door `H_p645_doorA` (6,0 E); after the ending, block 24 on map 17: `H_p651_end` (0,5 E), *loaded* |

**Note for the lanes:** these reach the squares with the real state (flags, party, items, NPCs) instead of pokes.
`player_lab/p655/pools_index.tsv` lists every kept save with its block, map, square, party; the side places (the
inns, the overland's random fights) are there. Main's `load_original_save` already takes the block from bank 0's 0x16
(game.json "_save"): this index agrees with it on all 34 loads.
