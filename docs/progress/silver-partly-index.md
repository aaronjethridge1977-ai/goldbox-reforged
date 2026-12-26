# Secret of the Silver Blades: the partly areas' saves (the original's kept saves at their open parts)

Player 656, 2026-12-26 (the Lead's 08:31 item, after the three route indexes). For each of the six "partly" rows of
`completion.md`'s Silver Blades table (8, 9, 10, 12, 13, 21), the kept save of party A (Player 130-162's run) nearest
each part its Evidence column leaves open. **Saves:** `~/gbr/goldbox-reforged/.lab/stuck/silver-partly/H_<name>/` (the
main checkout's `.lab`, git-ignored; 39 folders, every one slot H as saved: copy the folder's files into the game's
`SAVE` and load slot H; the walking menu comes up). No new save was needed. Real flags, no pokes; the fights before the
open pages are Combat's and the party's own (not played here).

**How read** (*files*; script `player_lab/p656/sidx.py`, its output `player_lab/p656/silver_index.tsv`: the 586 Silver
saves among the 1,535 folders of `player_lab/.lab/player/saves/p2start/`, those with a 5,469-byte `SAVGAM<x>.DAT` and
439-byte members). `SAVGAM<x>.DAT`: byte 0 the ECL file (disk), the cells as words from byte 1
(`OriginalSave.cell_address`; ours' cell = the game's less 0x200):
- **cell 0x49F2 (save byte 0x1E5; the game's 0x4BF2) is the loaded block**, as Champions and Death Knights;
- **cell 0x4A69 (byte 0x2D3; the game's 0x4C69) the lift's level** (1-4 in block 49, 5-8 in 50, 9-10 in 51, 0 the
  temple level; it stays at the last level taken: 10 in every save after the Mines);
- cell 0x4A05 (byte 0x20B; 0x4C05) the block's own level (49: level less 1; 50: less 5; 51: 9 is 0, 10 is 1);
- **cell 0x4A87 (byte 0x30F; 0x4C87) the Dungeon's level** (64: 10-7; 65: 6-3; 66: 2-1; Player 140-141's numbering);
- bytes 0x1401-0x1403 x, y, facing x 2. In the Mines the place line shows other cells (e.g. "18,33 N" at 1,1): the
  square here is the map's.
Members (`content/silverblades/record.json`, Silver's column): name at 0 (a length byte), max HP 0x70, highest level
0xEE, status 0x1A6, HP 0x1B5. Party: GARRET, DURGIN, KELVAN, ALWYN, TOMAS, NESSA (6); VALA from level 6's throne room (7);
SIR DERIC from the Drider Base (8). Status 4 = unconscious.

**Second look:** the saves marked *loaded* were loaded in DOSBox (:97, 2026-12-26 09:40-09:48, `player_lab/p656/look.sh
<folder>`: clears slot H in sbroot/SAVE, copies the folder, `p160/load.sh H`, reads the live x/y/facing (DS 0x89D7) and
cells 0x4BF2, 0x4C69, 0x4C05, 0x4C87 by `p160/pos.py`; frame `p656/<folder>.png`): **all 17 showed the file's block,
level, square and facing** (`p656/looks1.txt`, `looks2.txt`). The rest are read from the file only.

The event squares below are GEO2's event bytes (`player_lab/p141/evg.py`, `BLK=49/65/66`) and the docs' sections.

| Row | Open part | Save (folder `H_...`) | Block, level, square | Party HP, n, levels | Keys from the save |
|---|---|---|---|---|---|
| 8 Mines 1-4 (ECL2.49) | level 1's arrival, the dead adventurer's SEARCH (treasure; at 1,1 from 0,1 E), the dig's gems | `p137l_mine1_hulks`; `p137o_mine1_done` *loaded* | 49, 1, 2,2 S; 1,1 N | 404/404, 6, 9-11 | o: on the dead adventurer's square (after level 1's events; the valuables taken: 0x4C72 16) |
| 8 | the lairs' TALK and WAIT (random answers), random encounters on byte 128 | `p137p_mine1_band` | 49, 1, 6,1 E | 404/404, 6, 9-11 | level 1 after a band's fight; the lairs are the six 192-197 rooms |
| 8 | level 2's barracks chests (the treasure after their guards) | `p137u_mine2_chest` *loaded* | 49, 2, 10,2 E | 404/404, 6, 9-11 | on the barracks' square (0xC0 at 10,2), after the chests' guards |
| 8 | level 3's wyvern lair (its treasure after the fight) | `p138e_lair_door`; `p138f_wyverns_won` | 49, 3, 6,10 E; 7,10 E | 414/414, 6, 10-11 | e: step E into the lair; f: after the fight |
| 8 | level 4's pouch (a treasure) | `p138g_mine4_pouch` *loaded* | 49, 4, 8,11 E | 414/414, 6, 10-11 | at the pouch's square |
| 9 Mines 5-8 (ECL2.50) | level 5's storage boxes' other treasures | `p138j_mine5_box` | 50, 5, 14,12 E | 414/414, 6, 10-11 | on the box room (0xC4 at 14,12) |
| 8/9 | **the barricade** (a tunnel end, 5,1; the Player met it on level 6) | `p138m_barricade_door`; `p138n_barricade_won` | 50, 6, 3,3 N; 12,7 W | 414/414, 6, 10-11 | m: level 6's lift; walk to 6,1 facing W, step W onto 5,1, ATTACK (`p138/bdoor.sh`); n: after the fight |
| 9 | **Vala's freeing** (level 6, the Lizard King's throne room) | `p138t_throne_door` *loaded*; `p138u_vala` *loaded* | 50, 6, 13,14 N; 14,14 E | 414/414, 6 / 514/514, 7 | t: step E into the throne room (14,14), ATTACK: the king's fight, then Vala's pages (`p138/kdoor.sh`); u: Vala in the party (7) |
| 9 | level 7's dead mage's loot | `p138x_mage_door` | 50, 7, 14,2 W | 514/514, 7, 10-13 | step W, SEARCH, the loot, then six umber hulks (`p138/m7.sh`) |
| 9 | level 8's tomb chest (Oswulf's tomb's pages after the first) | `p138zb_mine8_done` | 50, 8, 7,10 E | 514/514, 7, 10-13 | level 8 after the tomb (named "done" by the run) |
| 9 | **the malfunctioning teleporter's drop** | `p139f_m8_tele` *loaded*; `p139g_m9_hulks` | 50, 8, 9,2 E; 51, 9, 13,3 W | 521/521, 7, 10-13 | f: step E onto 10,2 (room event 0), ENTER: the drop to level 9, 13,3, among ten umber hulks (`p139/tele.sh`); g: after that fight (311/521) |
| 10 Mines 9-10 (ECL2.51) | **the barrier item's page after its fight** (event 2, 0x8992) | `p139i_m9_artdoor`; `p139j_m9_artifact` *loaded* | 51, 9, 0,10 S; 3,0 S | 521/521 / 475/521, 7 | i: step S (the fold to 3,0), CHARGE: 5 gargoyles, 5 margoyles (`p139/art.sh`); j: after the fight, on event 2's square |
| 10 | level 10's lairs' pages after their fights (0x8C7A-0x8D33) | `p139l_mine10_lift`; `p139m_m10_pat1door` | 51, 10, 3,3 N; 6,3 E | 521/521, 7, 10-13 | l: level 10's lift; m: the first patrol's door (step E); patrols 2-6 have door saves too (`p139q`..`p139y` in p2start) |
| 10 | **the cavern's pages after its fight** (event 63, 0x8EEE) | `p139z_m10_breachdoor` *loaded*; `p139z_m10_breach` | 51, 10, 12,15 E; 13,15 E | 521/521, 7, 10-13 | door: step E onto 13,15 (event 63: the dead miners, then the fight at once); breach: after it, on the cavern's square |
| 12 Dungeon (ECL2.65) | the level's arrival (level 6) | `p141c_d6_hulks` *loaded* | 65 (lvl 6), 0,13 S | 532/532, 7, 11-13 | the bottom-left quarter, after the umber hulks |
| 12 | the driders' loot (after its fight) | `p141k_d5_done` | 65 (5), 8,15 S | 532/532, 7, 11-13 | level 5 after the driders (FLEE was the checked branch) |
| 12 | **the silver key after its fight** (event 25, 1,8 from 2,8 W; pyro-hydras) | `p141n_d4_rested`; `p141o_d4_silverkey` *loaded* | 65 (4), 1,3 E; 1,8 W | 532/532; 419/532 (ALWYN 4), 7 | n: before (walk to 2,8 facing W, step W, ATTACK); o: after the fight on the key's square |
| 12 | **the gyno-sphinx cell** (event 34, 12-13,0-1; no plain neighbour) | `p141s_d3_sphinx` *loaded* | 65 (3), 11,0 E | 532/532, 7, 11-13 | step E onto 12,0 |
| 12 | the other treasures and traps (the armory) | `p141x_d3_armory` *loaded* | 65 (3), 15,9 N | 532/532, 7, 11-13 | on the armory's square (event 38; `p141/armory.sh`: hulks then hydras) |
| 13 Dungeon (ECL2.66) | the level's arrival (level 2) | `p141aa_d2_arrive` | 66 (2), 0,7 W | 535/535, 7, 11-13 | from 65's 13,9 W |
| 13 | **the blind mage's cells** (event 10, 7-10,6; the cells event 9, 7-10,2: no plain neighbour) | `p141ab_d2_hulks` *loaded* | 66 (2), 2,7 S | 535/535, 7, 11-13 | after the umber hulks (2-3,7); walk E along y 6-7 to 7,6 |
| 13 | the other treasures: the mage's cache (NACACIA), the trap illusion (scrolls), the hydras' large treasure | `p141ad_d2_cache`; `p141ae_d2_trap`; `p141af_d2_hydras` | 66 (2), 12,6 W; 4,0 N; 1,1 W | 535/535, 7, 11-13 | each on or beside its square (events 12, 6, 5) |
| 13 | **the screaming illusion** (event 13, 15,3: DAMAGE rolls; ATTACK IMAGE) | `p141ah_d2_mages` *loaded*; `p141ai_d2_done` | 66 (2), 13,1 W; 15,0 N | 535/535, 7, 11-13 | ai: walk S from 15,0 to 15,3 |
| 13 | **the gold key after its fight** (event 25, 2-3,11-12: four purple worms) | `p143a_d1_order` *loaded*; `p143b_d1_goldkey` *loaded* | 66 (1), 1,10 N; 2,11 S | 605/605, 8, 10-13 | a: before (after the door guards); b: after the worms ("TAKE THE GOLD KEY" follows the treasure screen, README Player 143) |
| 21 Sanctum (ECL3.99) | **the pages after the gem's fight** (0x8600-0x881D) | `p161e_99_vaultdoor2`; `p161f_99_vaultwon` *loaded* | 99, 1,3 N; 1,2 N | 630/640; 528/640, 8, 10-15 | e: N into the Vault, EXPLORE ROOM: the fight; f: saved at once after it, the texts shown (also `.lab/stuck/silver-player-p161f-vaultwon/`) |

Not found among the kept saves: a save on level 9's other events (18, 21, 22, 25, 30, 33, 43) beyond the patrols' doors;
the acolytes' rooms of the Temple (row 7, minor; temple saves `p137i_temple_loot`, `p138h_temple_rested` at 8,0 S).
