# Death Knights of Krynn: what changes from Champions of Krynn and Pools of Darkness

The Lead's item (2026-12-22 18:5x, from Jeremy's yes the same day, 17:3x): Death Knights of Krynn in our engine. **Step 1,
research only, no engine code**, in the form of `docs/champions-changes.md`: what our engine needs to run Death Knights
(DKK, the GOG copy), and which of the Pools of Darkness generation's prerequisites (`docs/krynn-plan.md` section 1b:
the script table, the .PTY save, the one-row combat menu) ours already has. Combat Chat 207, 2026-12-22 18:58-.
Sources, each line tagged:

- *files*: DKK's own game files (the project's `Death Knights of Krynn` folder, read only, never committed), decoded
  with our tools (`tools/dax.py check`: **631 blocks, 0 size mismatches**; `tools/ecl.py --pools`: **all 25 script
  blocks of ECL1-3 decode with no errors**, every one loaded at 0x8000) or read from their strings (START.EXE's strings
  are readable; GAME.OVR is an `FBOV` overlay).
- *save*: the six characters and the saved game in the folder's `SAVE` (slot A: SIR DRYDEN, LILLITH, TANAR, FLAVIUS,
  NEACAIL, CELESTE).
- *Player*: seen live in DOSBox by the Player lane, which played DKK through to its ending (Player 468, 2026-12-22;
  `tools/original_player/orig.py` "deathknights", Players 419-421, Coach 33). Their fight saves for Jeremy are in
  `.lab/for-jeremy/deathknights-*` (the j12 crypts, the Dread Wolf, Sturm's altar, the vampires' ambush, Sir Durfey,
  Lord Soth).
- *rebuild*: Talonius' Pools of Darkness rebuild, **read only to learn the rule; nothing copied** (CLAUDE.md). No rebuild
  exists for any Krynn game, so a rule read there is Pools', and DKK's needs its own sighting.
- **open**: not settled.

Lab: `~/gbr/combat_lab/combat207/dk/` (`ecl_stats.txt`: opcodes, CALL keys and cells by count, from
`combat207/tools/dkops.py`; `ecl1-3_list.txt`; `start_strings.txt`, `ovr_strings.txt`; test pictures).

## The prerequisites: what ours has

`docs/krynn-plan.md` (1b, and "Before Death Knights starts") makes the Pools of Darkness generation a condition. Ours
has none of it in the engine yet; there is no `content/pools/`.

| Prerequisite | DKK's | Ours today | Size |
|---|---|---|---|
| **The script table** | Pools' opcode table: the 25 blocks decode with it, none with Curse's (*files*). Only opcodes 0x00-0x41 are used; none past 0x41. | **Partial, tools only.** `tools/ecl.py --pools` holds Pools' operand counts (main chat 163, from the rebuild). The engine reads a game's `ecl.json` "ops" (names and counts by opcode: `ecl_script.gd`), so the table can come from content, but `ecl_vm.gd` runs ops **by name**, and **11 of Pools' names DKK uses have no handler in ours** (next table). | Medium: a handler per new name, each seen in DOSBox. |
| **The .PTY save** | `SAVGAMA.PTY` 2,913 bytes (Pools' 1,364) and `VAULTA.DAT`; the characters as **four files each** (.GAM, .WIZ, .JNK, .EFF) (*files*, *save*). | **None.** `main.gd` load_original_save reads only `SAVGAM<x>.DAT`; `original_save.gd` writes only that. | Medium: a new reader and writer; the record map from the saves and DOSBox. |
| **The one-row combat menu** | START.EXE's string `Move Aim Use Cast Turn Guard Quick@Delay Bandage Yell View Speed End` (*files*): mixed case; the `@` breaks it. In Pools' menu routine a `@` puts the rest **on a second line**, each word's capital is its hotkey, and only the words the game registers for the moment are shown (*rebuild*; **seen in DKK, section 7**: Up/Down swap rows by position, a hotkey acts at once). So it is **one menu over two lines**, not one row. | **None.** Ours draws one-line, upper-case menus; no `@` break, no mixed case, no capital-letter hotkeys (grep: nothing in `scripts/`). The camp's, the shops' and the walking menus are the same mixed-case kind (`Move Area Cast View Encamp Search Look`; `Save View Magic Rest Alter Fix Exit`; `Buy View Take Pool Share Appraise Exit`) (*files*). | Medium: every menu in the game, not just combat's (Combat lane with main). |

**Pools' names DKK uses that ours has no handler for** (counts from `ecl_stats.txt`, *files*; the names are ours, from
`tools/ecl.py`): WAIT_KEY 0x1D (952 uses), CLEAR_TEXT_EXIT 0x23 (440), YES_NO 0x22 (158), MENU_HORIZONTAL_BOX 0x31
(69), JOURNAL_ENTRY 0x1F (42), PLAY_SOUND 0x2C (26), LOAD_FILES 0x21 (23), ENCOUNTER_NOP 0x29 (8), SHOP 0x3C (8),
FIND_NPC 0x37 (6), REMOVE_MEMBER 0x3E (5). **Same name, other operands:** SPRITE_START 0x0C takes 4 (ours 3; 198 uses),
TREASURE 0x27 takes 4 with a list (ours 8; 53 uses). **Not used by DKK:** CLOCK 0x34, FIND_ITEM 0x32, HAS_EFFECT 0x3F,
TAKE_ITEMS 0x40, opcode 0x15. **Open:** every other opcode keeps Pool's operand count in Pools' table, but whether it
keeps Pool's meaning (PARTY_CHECK, MENU_HORIZONTAL, COMBAT, ...) is unchecked: ecl.py's table only records counts.

## Ours for Death Knights (the engine changes by area, main path first)

What the engine needs, in the order a new game's start meets it.

**Step 3 (the Lead, 2026-12-22 19:5x: build, in this order; target DKK's first town walkable, compared in DOSBox).**
Done so far: **items 1 (part), 3, 4 (load)**, Combat 210: the pack (`game.json`, `ecl.json` with Pools' table and
Champions' banks, `record.json`), `GBR_GAME=deathknights`, and **an original's save loads** (`SAVGAM<x>.PTY`, cells as
bytes, the .GAM / .JNK / .EFF members): the shipped slot A to the party menu, coach3's B (ECL1.16, 7,13 N) and
combat208's J (ECL3.98, 8,14 W 21:52) into the area. Then **item 2's first three handlers** (WAIT_KEY, YES_NO,
CLEAR_TEXT_EXIT; section 4) and **LOAD_FILES with the walls** (section 1): the outpost's walls drawn as the original's.
Then the view's **backdrop** (indoors BACK block = wall set id, outdoors SKYGRND block 2; cap/back_vs.png), **move
mode** (arrows only after M, row 24 EXIT; DOSBox m2/m3) and **unselected names in magenta** (n1, m1, w4).
Walked in both (coach C, 2026-12-22 20:2x): 6,9 to 7,9 E blocked, N blocked, W, N through the door to 6,8 and 6,7, the
same squares, facings and clock (05:25-05:29) in each, walls and doors alike in all four facings.
Then **the frame** (block 202's corners, rules, joints, every cell by its frame neighbours: `frame.fixed` with `tl`;
cap/w1 and m1 cell for cell), **the moons** at columns 8, 19, 30 as Champions' (phase cells checked on slots A-J against
combat208's frames; Lunitari's full disc is colour 13, drawn: `moons.opaque`), **the lit word inverse** (`menus`;
cap/m2), the name colour by the record's **can-level-up byte** (.GAM 0xC6; Pools' rule; B cyan, C and J magenta but
SIR LOIN), and **the opening story from the Coach's B** (block 16 saved with the view off): no map until LOAD_FILES
names one (`maps_by_load_files`), BIGPIC 112 and up (`big_pictures`), PLAY_SOUND quiet, SPRITE_START drawing nothing
with the view off (ecl.json rule `sprite_3d_only`), the party's marker on PICTURE 112 (8X8D1 block 204). DOSBox: B,
BEGIN ADVENTURING, ten screens (cap/b1-b10): b4-b9 equal pixel for pixel, b1-b3 but ours' mini-map (QoL).
**The two-row menus** are combat's (section 7); every other menu seen is one row and now drawn as the original's.
Then (Combat 211) **the opening fight's start** (ECL1.16: CLEAR_MON, LOAD_MON 1, 4, 1; 0, 4, 0; 64, 4, 64; COMBAT;
DOSBox from the Coach's B, lab combat211 s10, f1-f3, m0-m5, k1-k6): **the knights' leadership** (GAME.OVR 0x237DE, the
fight routine's first call at 0x8C11, before the field: every figure's quick byte reset, a hostile one's set, a
friendly one's only for a computer-run record (npc 128+); then each party knight (knight level, record 0x4C, above 0;
status OKAY) tries each friendly computer-run figure still on quick with INT over 3, in list order: led when 20 / 40 /
80 by the knighthood byte 0x22 (1-3; another value leaves the chance unset) + 5 per CHA over 13 beats 1d100 (0x23734;
the dice 0x30EAC); a led figure is the player's; only the first lead is named: `  USING LEADERSHIP ABILITY` (row 1,
magenta), `SIR LOIN LEADS SOLAMNIC KNIGHT.` (row 3, white), PRESS BUTTON OR ENTER TO CONTINUE (row 24, magenta, not
lit), the screen cleared to its outer frame: ours equal pixel for pixel (s10 / ours x10)); **monsters by the record's
side** (hostile byte 0xC9: MON1CHA 64's SOLAMNIC KNIGHT 0, four beside the party, f1); **the menu on two rows**
(section 7; ours' rows 0, 22 and 24 of the first menu equal (f3 / ours v0), row 23 but CAST, the .WIZ not read; Enter
takes the lit word: MOVE (m1, k5); leaving MOVE by Enter or Esc lights MOVE again (k2, k4, k6; one frame, m2, had END
lit: open)); **no combat palette** (the panel and rows 23-24 black) and **the moons on the fight's top bar**.
**The fight's field** (`scripts/combat/pools_wild.gd`, game.json `pools_wild`): the cell 0x49E6 picks DUNGCOM 1 (the
builder at GAME.OVR 0xC606) or WILDCOM 1 (0xCDF2: fill 69 of ground, river when 0x49F3 is set (0xC7C0, 0xC6FB), trees
(0xC95F), features (0xCC74, 0xCAF6)); every density and constant there is Pools' (Talonius' Pools combatst.pas, read
only), the terrain table from START.EXE (DS 0x4424, classes DS 0x3AE). Ours (w0) draws the same pictures, the party
placed by the same rule; the fields differ by the dice. **The .WIZ** (main.gd `_load_spells_file`, game.json
`spells_file`): 73 memorized bytes (0x80 learning), the known flags from 0x49 + id (115), DKK's spell table (114
names from GAME.OVR 0x1152E, entries 0x12770). **CAST's page** (cs1 / ours e1: 0 pixels differ): each spell once with
its count (SLEEP (2), STINKING CLOUD (3)), the lit spell inverse from column 3, CAST straight after `CHOOSE SPELL:`
(`cast_list_inverse`, `cast_menu_col` 13). **AIM** (a2 / ours h1: rows 23-24 equal): `AIM: NEXT`, one column after the
colon (`fight_menu.aim_gap` 1); the panel as Pool's (name yellow, HITPOINTS, AC, no weapon line for a monster).
**A spell's AIM** (MOONSHINE's STINKING CLOUD, BOO BEGONE's CURE SERIOUS WOUNDS; n3, q3): the aim starts on the
caster, TARGET offered, the panel the aimed figure's without the CASTS A SPELL line (`fight_menu.aim_clears_message`;
Talonius' Pools magic.pas, read only, prints that line before the aim: whether DKK shows it for a moment is not seen,
the cast ran faster than the key grabs). **ABORT SPELL** (Esc or EXIT at a spell's aim; n4, q4, q7, q9):
`SPELL:<name>` kept on row 23, `ABORT SPELL` magenta with no question mark, YES straight after it (column 11) and lit
whichever AIM word was lit; YES ends the turn (n7); NO goes back to AIM with PREV lit (q5, q8: the shared light)
(`fight_menu.abort`). Ours (seed 4, the original's aim cycle): equal outside the field. **SPECIAL** heads a level-0
spell (BOO BEGONE's SILENCE 15' RADIUS, n8; `spell_level_zero`; CharacterSheet.level_word for every spell list): ours
e10 vs n8 0 pixels. **The effect ids** (`effects_own`, lab combat211/fx): DKK's handler table, DS:0xBE7E + 4 x id
(GAME.OVR 0x1E50D, six slots patched at 0x2F255), compared by normalized code with Champions' same ids: 69 are
Champions' (its reading kept, base 0x300), the other 52 held as 0x400 + id with no rule. Before, every id ran as
Pool's: the SKEL WARRIOR's 103 TURNED GASEOUS AND ESCAPED as Pool's vampire. Not compared: the condition lists; ids
15, 22, 30, 39, 73, 110, 117 are close to Champions' (0.7-0.85) and wait for a reading.
(Correction: commit ac10a8dd's message called CAST and AIM equal from frames a sh.py grab had overwritten; the frames
above were taken again.)
**After the fight** (DOSBox, every member on QUICK: won, AXEL GREASE and MOONSHINE at 0 HP): the keep's 3D view at
6,9 S 05:35, MANY ARE IN AGONY. HELP WITH HEALING? YES NO (lab combat211/y1.png; the original left there for the
next run). Next on the main path: ours to that question and past it (the first town walkable, compared in DOSBox);
the spell's cast itself (its lines and pictures) with a film (ffmpeg on :90), the key grabs being too slow.
**CONTINUE BATTLE?** (a key during QUICK; zz1 / ours x3: row 24 equal): `CONTINUE BATTLE?`, a space, YES from column 17, NO lit, nothing added to the panel (`fight_menu.continue_prompt`); ours' panel still held the last figure's IS GUARDING line where the original's had none (one frame: open).
**From the fight to the keep (Combat 212, lab combat212; the original on :90 from the fight's end, two films):**
**Operand counts by DKK's own dispatch** (GAME.OVR 0x3100-0x3500, lab tools/optable.py): all as Pools' but **0x21
LOAD_FILES and 0x37 LOAD_WALLS, 3 operands each** (ECL1.36 0x805A `21 00 24 00 7f 00 ff`); ours read 2 and stopped at
7,13 N after NEW_ECL 36. The walls by area (LOAD_WALLS' first): ECL1.2 2, 1.32 2, 1.33 1, 1.34 1/2, 1.36 1, 2.48 2,
2.49 3, 2.50 3/7, 2.51 7, 2.64 4, 2.65-67 1, 3.80 1, 3.81 5, 3.82 6, 3.83 5/1, 3.84 1, 3.96-99 7 (slots 1-3 not built: **Combat 223, every one of DKK's 29 LOAD_WALLS passes 127, 127 after the set** (lab combat223/tools walls_all.txt, ECL1-3 every block), so the third operand and slots 1-3 never take a set; the saves' 0xA09-0xA0B are 0 in all ten slots: nothing to build).
**The walk to the temple** (0,8 E YOU WALK UP TO THE MAIN GATE. to 6,9 S): the script's moves are jumps
(`script_moves_jump`; ours had walked round the gate wall). **LOADING...PLEASE WAIT** (START.EXE 0xF561; the Lead
03:37: draw it): green on row 24 after a load (a new block, a fight's results) until a menu or prompt (`loading_line`).
**The results page** (`loot` found_text, won_row_always, press_own): 0 pixels against film frame e2/f0123 (3891 XP).
**The healing question:** SPELL (0x3B, 0x2994) searches each member's .WIZ slots 0..0x49 (`spell_wiz_slots`); the
character window's 0x1B..0x64 are the slots (`window_wiz`), so the script's id + 128 there leaves the cast pending.
**The commander's gift:** TREASURE (0x27, 0x2150: three coins, a count and item ids into ITEM0.DAX's 17-byte
definitions; `treasure_item_ids`), GIVE_EXP (0x41, 0x2E0E) as Silver Blades' (`award_experience`: no x100; its
Congratulations line not caught at 10 frames a second: frames 47/48 of film/exit.mkv), 0x29 does nothing (0x30E6);
the page THE PARTY HAS FOUND TREASURE / EACH CHARACTER RECEIVES 80 (item 76, a +1: 400 / 5 standing), the treasure
picture PIC 60, THERE IS STILL TREASURE LEFT with NO lit and Enter taking it (`ask_no_lit`, `ask_enter`; o_ex1.png
and the film), then the walking menu on MOVE. **AREA** (o_area.png): DKK's block 202 has its own symbols, walls from 25
and arrows from 41 (`area_symbols`): pixel-equal. **The keep walked** (6,9 to the tower stairs at 11,3 E, YES, 12,3,
12,2, back through 11,6 THE KEEP'S UPPER STORY., 9,7 THE KEEP'S LOWER STORY., to 11,8 E THE KEEP WELL. THIRSTY?):
23 frames, the view and every text row equal; the question stays after YES_NO (Pools' EclYesNo clears row 24 only) and
a step keeps the text until the next key (`step_keeps_text`; Pools' MapMainMenu). **The camp** (o_c1-o_c4): THE
PARTY MAKES CAMP (no dots), PIC 59, no CAMP: label, SAVE lit, REST's words as Curse's, REST TIME 00:04:15 for BAND
AIDA's cure (a cast stays pending: `spells_pending`, Pools' RemoveSpell), the rest's 4:15, REST lit after, ENCAMP lit
on the walking menu after (`walk_light_kept`): equal outside the place line. **The commander's chamber** (after the
rest: 11,8 W to 8,7 W SPIRAL STAIRS. GO UP?, YES: YOU CLIMB THE STAIR. and 9,7 E THE KEEP'S UPPER STORY., then 11,8 E):
'I AM POST COMMANDER BERTIL. I NEED YOUR HELP.' with his figure (SPRITE_START 64, 0, 255, 0: picture 255 keeps the
figure, `picture_255_figure` as Silver Blades'; DKK's ALTER has no PICS, so figures always show: `monsters_always`),
WILL YOU HELP? YES NO, 'PICK A DUTY.' CEMETERY PATROL GUARD, Enter taking the lit word each time (`enter_takes_lit`,
`walk_enter_takes_lit`, the YES_NO kind too), CEMETERY's 'GO TO THE TEMPLE...', 'REMEMBER, THE TOWN IS SEALED.', the
party set back on 10,8 E (lab combat212 o_w51-o_w65, o_b0-o_b8): every frame equal outside the party panel. Next on
the path: the cemetery duty from the temple. Still open on this path: ALTER's words (ORDER DROP SPEED ICON LEVEL EXIT,
o_alt.png; ours' not compared); the names' level-up colour
after a fight (the original's magenta: CanLevelUp after AwardExperience; DKK's level tables not in ours); the place
line drawn before the view on a step (the original; ours after); the text after the results page typing with LOADING
before its PRESS (ours shows PRESS at once).
**The outpost (Combat 213, lab combat213; the original on :90 from the commander's talk):** **the cemetery duty**
(10,8 down the keep to 6,9: 8,7 descends with no question, the story kept by 4C1B; 11,6 E on the lower story 'THE TOWN
IS SEALED.'; the spiral stairs at 8,7 W GO UP?, 12,3 W STAIRS. GO DOWN INTO THE TOWN?): the priest's pages (PIC 85),
the scripted walk 6,9 to 11,5 W by the path table (9D83: a facing per stretch, CALL 0xC01E per square, the clock
kept), THE TOWN CEMETERY., SOLEMNLY ... AT LAST IT IS DONE., THE OTHERS WHEEL THE CARTS AWAY (4C2D 1 to 3): every frame
equal outside the party panel and the clock (film/fun.mkv; ours f1-f4). **The barracks** (6,10 from 7,10: BARRACKS.,
NO ONE IS HERE.), **the inn** (6,4 entered through 6,3's wall 1: THE INNKEEP GREETS YOU. 'FOR YOU, OUR BEST ROOM. TO
THE LEFT.'; 7,4 A NICE ROOM.; out through the wrong wall 'GODS SPEED YOU BACK.', the walking keys ignored at its
PRESS): equal. **The weapons store** (5,6 from 5,7; SHOP 0x3C, GAME.OVR 0x30EF: shop n's first index, count and ITEM0
ids in START.EXE's data segment, DS:0 at file 0xB9AB, `shop_tables`; each item the list's head, so BANDED MAIL first,
4 DARTS last; the list in memory holds price 1 where ITEM0 has 0; a count over 1 multiplies the price, `price_by_count`
(GAME.OVR 0x637E, 0x6743); scale 16 the base price, `scale_16_base`; PERSONAL FUNDS / POOLED FUNDS on rows 20-21,
`funds_lines`; ITEMS : BUY EXIT, `items_prompt`; E from the list keeps BUY lit, `list_exit_keeps_lit`): LONG SWORD
bought for 7 (1410 to 1403), 4 DARTS for 4 (1399), every list frame pixel-equal (o_s1-o_s8). Ours had said
unhandled SHOP. **The bar** (5,9 from 5,10: THE BAR IS CROWDED. HAVE A DRINK?, YOU DRINK., NOW WHAT DO YOU DO with TALK
DRINK LEAVE): MENU_HORIZONTAL_BOX (0x31) adds START.EXE's "what do you do" (0xE1B8, `menu_box_prompt`); TALK before
the patrol (4C2D < 5) asks again; LEAVE 'GODS SPEED YOU BACK.' at 5,10. **The bank** (7,5 from 7,6: THE BANK. NEED
MONEY SERVICES?, YES: NEW_ECL 35, whose init with 4CF8 = 1 sets 0x4D00 and runs COMBAT: the vault; EXIT goes NEW_ECL
36 and the bank's question again): BANK OF GARGATH on row 15 (START.EXE 0xE297), VIEW TAKE POOL MONEY ITEMS EXIT,
MONEY's coin list in the text window (SELECT TYPE OF COIN SELECT EXIT, HOW MUCH STEEL WILL YOU DEPOSIT?), ITEMS the
item page with DEPOSIT; the slot's VAULTB.DAT (three 32-bit coin totals: 7500 steel), TMPVAULT.DAT after (75 bytes:
7600 and the STAFF SLING's 63 bytes); `vault` coins, item_size, temp_file, deposit_words, caption; `coin_menu`.
0x4CF8 isn't written by any script: the engine sets it in a loop over the members (GAME.OVR 0x5E2D-0x5E53), so far
seen 0 in slot B and 1 after the original's opening fight (LUNA TICK fell there; ours' autowin felled no one, so ours
took the deposit script ECL1.35 0x8028 WE WILL STORE MONEY ... until the lab poked the save's byte 0x1F9). The rule
behind it is open. **The PRESS prompt and the lit member:** at a script's PRESS BUTTON OR ENTER TO CONTINUE (and,
by Pools of Darkness' EclHMenu, its menus) Up lights the member before, Down the next, the prompt kept; Right does
nothing; YES NO leaves the light (o_u1-o_u8: A PLAIN HOME. BOO BEGONE, Up BAND AIDA, Up AXEL GREASE, Down, Down;
`press_steps_member`). Ours had lit the first member.
Next on the path, seen in the original only (lab combat213 o_p0-o_p13): the commander's second talk at 11,8 E
upper story (from 7,7 E into 8,7 SPIRAL STAIRS. GO UP?, THE KEEP'S UPPER STORY.): SIR BERTIL TALKS WITH ANOTHER KNIGHT,
SIR GARREN. ... 'SHOULD WE ATTACK?' YES NO (ECL1.36 0x8D67: YES 'NO MATTER.', NO 'I AGREE.' + WE WILL KEEP OUR VIGIL.'
GARREN STORMS OUT.), 'READY FOR A TASK?' (YES 'SUPERB!', 4C2D 4), PICK A DUTY with CEMETERY (TRY ANOTHER: 4CEF),
PATROL 'REPORT TO AYN RAMPIKE, MY ADJUTANT. SHE'S OUT INSPECTING THE TOWN WALL.', 'REMEMBER, THE TOWN IS SEALED.', the
party set back on 10,8 E. Ours not run there yet; where Ayn is met not found yet (0x9C13 is called from the bar's TALK
once 4C2D is 5, and from 0x8C00). An item's DEPOSIT shows no
line: the item goes at once and the light moves to the item above (film/dep.mkv at 20 fps, frame 31, and o_v7;
`vault.deposit_note` false). The items page puts the names at column 6 ( YES PLATE MAIL +1; o_bk4, and again
o_v8b after the vault; `menus.item_name_col`), Pool's at 7. TMPVAULT.DAT after the STAFF SLING's deposit: 75
bytes as the original's, coins and item fields equal; the name buffer (bytes 0-0x29: the original writes 0x0C "Staff
Sling " over the old text, ours keeps the save's 0x11 " No  Staff Sling") and bytes 0x2A-0x2D (the original 08 00 13
58, ours the save's 13 E5 71 0D) differ: scratch (the name is built again on reading), not changed. Still open here: the vault's TAKE and POOL not compared; the ALTER words.
Not yet: writing a .PTY (ours refuses to save rather than write Pool's layout), SKYGRND 1 (night sky: when), the
can-level-up byte set again at GIVE_EXP / after a fight, the other handlers, the foes' turns and pictures compared
(they start out of view in both), the panel's weapon line, YELL (DKK's string has it; the rule not seen), LOAD_WALLS'
slots 1-3.

**The patrol and the way out (Combat 214, lab combat214; the original on :90, saved to slots E, G, H, I on the way:
E at 10,8 E after PATROL, G on the tower after Ayn, H after the patrol's fight, I at 0,7 W; ours loads each with
dkwinE.sh, so a step costs a minute, not the 12-minute walk from B):** **the commander's second talk** in ours from B
(p0-p13: SPIRAL STAIRS, THE KEEP'S UPPER STORY., SIR GARREN ... PATROL, REPORT TO AYN RAMPIKE): every frame equal outside
the clock and the party panel. **Ayn Rampike:** PATROL from the commander only sends the party to her (4CEE stays 0;
stepping on the patrol square 9,3 then does nothing). She waits on the towers: each step up onto a tower stair square
(event 14 with the square's 0x80 bit: 12,3, 3,6, 3,9, 12,12; ECL1.36 0x92FB) adds 1 to 4C1A (reset to 0 when PATROL is
picked, 0x9019), and on the fourth, with 4C2D 4: SOLDIERS DRAW NEAR. A COMELY WOMAN STEPS FROM AMONG THEM. (9C06's
figure 64), 'AH, VOLUNTEERS. WHAT'S YOUR TASK?' CEMETERY PATROL GUARD; PATROL: 4C2D 5, 4CEE 1, 'WANDER THE OUTPOST,
ALERT FOR INVADERS. PATROL UNTIL RELIEVED.', 'WELL MET, MY FRIENDS.' (the stairs: 11,3 E STAIRS. GO UP INTO THE TOWER?
YES to 12,3, the question kept; back W GO DOWN INTO THE TOWN?, the text cleared). Then CLEAR_TEXT_EXIT (0x9446) drops
her figure: ours kept it (fixed). **The patrol:** event 19 (9,3 or 5,13; 0x955F) with 4CEE 1: YOU HEAR FAINT
FOOTSTEPS., ENEMY TROOPS ATTACK! (figure 70), the fight (LOAD_MON 67 x3, 70 x 4C14, 72 x2: three BLACK WIZARDs, a
PATRIARCH, EVIL WARRIORs); after it 4CEE 2; the treasure's THERE IS STILL TREASURE LEFT. DO YOU ... has one space
(fixed). Event 24 (8,3 or 8,10; 0x9934) with 4CEE 2: 'WE RELIEVE YOU.' (figure 64), 4C2D 6, 4CEE 0. **The end of the
outpost** at the commander's square (11,8 upper story) with 4C2D 6: AYN RAMPIKE IS HERE WITH AN OLD KNIGHT., 'MEET SIR
THOM, AND HEED HIS STORY.', JOURNAL_ENTRY 8 (THIS IS RECORDED AS JOURNAL ENTRY 8., START.EXE 0xE05E; ours had none),
AYN CONFIDES ... DREAM MERCHANT, SIR BERTIL MEETS YOU. 'GOOD NEWS! OUR FOES HAVE LEFT. YOU ARE FREE TO GO ... KALAMAN',
'FAREWELL.', GIVE_EXP 50000, 'GODS SPEED YOU BACK.' at 10,8 (4C2D 7; the step's script then sets 4C37 bit 4: the gates
open). **The gate:** on move, a wall of type 5 ahead (4,7 / 4,8 W, 11,6 E) with 4C37 bit 4 moves the party two squares
(0x8419) and calls the refresh, which reads the wall ahead again (the guard's GOOD DAY. figure was up): ours kept the 5
and went through again (fixed: ecl.json refresh_reads_wall_ahead). Off the map's edge: LEAVE THE OUTPOST? (0x8467),
YES: NEW_ECL 17, the overland: YOU ARE AT THE GARGATH OUTPOST. DO YOU ENTER? over the map: pixel-equal. After a LOAD
the init sets 4C00 1, so the first step skips the on-move (no gate, no question: both wrap to 15,7 W; seen in both,
the original restarted on slot I). **The vault's TAKE and POOL** (slot E, 7600 steel, STAFF SLING, RING): TAKE: MONEY
ITEMS EXIT opens on MONEY with BANK OF GARGATH kept on row 15; MONEY the full-page coin list, HOW MUCH STEEL  WILL YOU
TAKE? (two spaces: START.EXE 0xC75A); ITEMS the plain list from row 1 (no LOOT title), ITEMS : TAKE EXIT, TAKE moves
the item with no line; back from TAKE the vault menu lights TAKE again (its own saved light); POOL pools the members'
coins into the vault, so MONEY leaves the menu: o_vt0-o_vt11 pixel-equal now (four fixes). **After a LOAD** both light the first member (the original restarted, LOAD E: lab combat214 o_le1, ours' e0). **Camp ALTER:** ORDER DROP
SPEED ICON LEVEL EXIT opening on ORDER, LEVEL's NOVICE ... CHAMPION with the cell's level lit (0x4CF4 1-5, VETERAN 3):
equal now (content only). Still open: the patrol fight's field (ours' camera and the figures' places differ: dice; the
dead LUNA TICK lies on the original's field, not seen on ours' screen), the fight's clock (the original 12:34 to 12:57),
Pools' to-hit shift by
difficulty (fxengine.pas, not in ours), the camp's cast and MEMORIZE menus' first word (by the code).

**The map of the lands and Kalaman (Combat 215, lab combat215; the original on :90; new original save J at Kalaman's
square on the overland, dkroot/SAVE, its old 19:11 files in combat215/bak; ours on combat215/dkgameJ with
`dkwinJ.sh`):** from slot I the party wraps to 15,7, and off the east edge LEAVE THE OUTPOST? then YOU ARE AT THE
GARGATH OUTPOST. DO YOU ENTER?; NO leaves the party on the map of the lands at 32,13 (game 0x4BC3, 0x4BC4). **ECL1.17**
(the map's script): the on-move (0x8239) steps by the heading [4BEA] (0x94B7...) and refuses a square whose terrain in
the 38 x 15 table at 0x9965 (row by y; the block has a 2-byte header before 0x8000) is 20 (THE MOUNTAINS ARE TOO
HIGH!!!) or 25 (YOU DON'T HAVE A BOAT!!!) (0x955B); values 1-17 are places (0x8267's ON_GOTO: 1 Kalaman 25,1, 2 the
cave 5,2, 3 Dargaard Keep 22,3, 4 Quazle 14,4, 5 the Cerberus graveyard 22,4, 6 Cerberus 23,4, 7 a strange town
31,5, 8 the High Clerist's Tower 2,8, 9 Vingaard Keep 11,9, 10 Throtl Keep 23,11, 11 Cekos 7,13, 12 Turef 22,13, 13
the Gargath outpost 33,13, 14-17 events); each step is 12 hours (seen twice: 13:17 at 32,13, 01:17 seven steps on,
13:17 seventeen more at Kalaman). The walking menu there is MOVE ENCAMP, MOVE's EXIT (o_j0); ours had the 3D walk's
seven words and no steps: **fixed** (game.json overland_walk, Champions' keys). The map's encounters (0x8B2E, by
time): YOU HAVE RUN INTO A GROUP OF UNDEAD. / WHAT DO YOU DO / ATTACK FLEE (0x931B; FLEE rolls d100 against 20 x the
difficulty, 0x8F27, its direction not read: YOU ESCAPE!, three times of three at VETERAN), THERE IS A PARTY OF HUMANS IN THE DISTANCE. ATTACK FLEE TALK WAIT (0x8D48); at 34,9
YOU SEE A GROUP OF SOLAMNIC KNIGHTS SURROUNDED BY UNDEAD. SAVE THEM / LEAVE (0x88EC; once: 0x4C3D bit 4 is set before
the menu; SAVE THEM is a fight, LOAD_MON 23, 22, 17, 64, then 10000 XP; the original's run took LEAVE). **Compared:**
the LOAD of J pixel-equal; a step and back to YOU ARE OUTSIDE THE CITY OF KALAMAN. DO YOU ENTER? pixel-equal; the
UNDEAD encounter's page equal outside the square and the moons (another day); Kalaman's CITY KNIGHTS GREET YOU. and
28 steps of its lanes (6,15 to 15,12: the signs 'BAZAAR GUARD / KNIGHTS OF SOLAMNIA', 'HEADLEY'S PUB', 'TEMPLE OF KAL'
by the wall ahead, 0x8678; KNIGHTS GUARD THE BAZAAR GATE.; CITIZENS STROLL IN THE LANE. by chance in both) equal
outside the lit member and ours' mini-map (which moves the clock up a row beside 15,12 N: QoL). **Open:** (1) **the
lit member at Kalaman's PRESS:** the original's Up and Down leave the light at the greeting's and the bazaar gate's
PRESS (DOSBox o_u0-o_u2, o_bz_*, after a LOAD in Kalaman o_F_*, with AXEL lit o_A_*: four looks), where Combat 213
saw them step it at the outpost's A PLAIN HOME. (combat213 o_u4-o_u8); ours steps it (press_steps_member), so ours lit
LUNA TICK after the gate's third Up. Pools' MenuHorizontalCharacterSelect (eclmenu.pas, read only) steps only with
zone inDungeon 1 (0x4BE6 reads 1 here) and not on the area map; both of Kalaman's PRESSes have a figure up
(SPRITE_START 64), A PLAIN HOME none: the likeliest rule, not yet found in GAME.OVR. (2) **Camp FIX:** the original's
camp has SAVE VIEW MAGIC REST ALTER FIX EXIT (o_x1); ours has no FIX for Death Knights (camp_fix.gd knows Curse's
and Silver Blades' rules; DKK's to read from GAME.OVR, Pools' camp.pas the nearest). (3) Kalaman's commander (event 24,
'GONE TO VINGAARD', at 1,4 by the map) not reached yet.

**Kalaman to its commander, the night sky, camp FIX (Combat 216, lab combat216; the original on :90, a new original
save A at Kalaman 2,3 E after the pavilion fight, the old A in combat216/bak; ours on combat216/dkgameF with
`dkwinF.sh`, slots F and A):** from slot F (6,13 N) by geo32's walls and doors (pass32.txt: door kind 1 passable; the
stalls' doors ask CUT THROUGH?, 0x8228) to 1,4: 4,8's merchant (YES NO, NO: 'COME AGAIN SOON.'), **2,3's 'DREAM
PAVILION.'** (event 22, 0x8DBE: once, 0x4C4D bit 2; SUDDENLY, MEN CHANGE FORM! and a fight, LOAD_MON 33 x 7: SIVAKs;
the original's QUICK won it with three left at 0 HP, then A CRY TO THE WEST! in move mode), and **1,4's event 24**
(0x8F5B: 'GONE TO VINGAARD' only while 0x4C4C > 2 by the compare; here 0x4C4C 1, so AIDES POINT SOUTH AND SHOUT,
'THEY TOOK HIM!', 0x4C08 1 (the bazaar's alarm), 0x4C0E 2 into the wall table: AHEAD THE FABRIC WALL IS SLASHED
OPEN.). Every page compared equal outside the lit member (below), the clock (the original's run 4 minutes ahead,
then its fight's 25) and the HP (ours' fight won by autowin). **Two fixes:** (1) **Left / Right move a script menu's
light** (game.json menus arrows_move_word; Pools' menucore.pas MenuHorizontal, read only): CUT THROUGH? YES NO,
Right lit NO and Enter took NO in the original (f/d0, f/e0, f/e1); ours kept YES and cut through. (2) **The night
sky from hour 14** (backdrop night_block 1, night_from_hour 14; Pools' view3d.pas DrawBackdrop takes its other sky
from clock[3] >= 14): the clouds at 13:41 (f/k0), the 88x44 dark sky over the day picture's top at 14:06 and 14:08
(f/l4, f/m2); ours' 1,3 and 1,4 frames pixel-equal after. **Camp FIX** (camp_rest fix silverblades; the slots from
.WIZ, spells_file slots_at 0xBC, four lists of eight): at 2,3 the rest was interrupted at 25 minutes ('GO TO AN
INN!', the on-rest script's chance, 0x80F4; nobody healed, back to the walking menu); at 6,11 (an event-32 square: no
interruption set) 14:49 -> 01:04 and again 01:04 -> 11:19 (f/Y3, f/Z1), 615 minutes = Silver's 360 + 15 x 5 first-
level + 60 x 3 fourth-level cleric slots (BAND AIDA, the only OKAY cleric), the pool spent in party order (SIR LOIN
0 -> 94, AXEL 0 -> 22; then AXEL -> 100, BAND AIDA 3 -> 63), FIX lit after; ours the same 615 minutes and order.
**Camp MAGIC** (menus first_word_on_open camp_magic, magic_memorize, magic_cast; camp_member_arrows): the original's
MAGIC opens on CAST whatever the camp's light (f/M0; ours lit SCRIBE, the camp's MAGIC place), MEMORIZE's list has
MEMORIZE lit (f/N0) and opens on the page's last spell line (SIR LOIN's RESIST COLD, BAND AIDA's HOLD PERSON, f/R0),
EXIT from it lights MEMORIZE (f/O0), Down steps the lit member at MAGIC (f/Q1 AXEL, f/Q2 BAND AIDA; ours didn't), and
EXIT from MAGIC lights MAGIC (f/S1). Ours now opens MAGIC on CAST and steps the member (lab ours/h1, i1). CAST's
first word is by the code only (Pools camp.pas). **Open:** ours' MEMORIZE opens nothing for DKK (BAND AIDA, slot F):
DKK's known flags (.WIZ 0x49+id) and slots (0xBC) aren't the member's spell book and slots yet, so the list's
first line isn't compared.
**Open:** (1) **the lit member at Kalaman's PRESS** (a fifth look: DREAM PAVILION's PRESS has no figure up and the
arrows still don't step, so the 'figure up' guess is out). Pools' MenuHorizontalCharacterSelect steps on an extended
key only when the interface isn't the area map and zone inDungeon is 1. The original's bank (far pointer DS:0x8C2D =
ECL 0x4B00) has the clock at 0x4BC6 (found by its value) and DKK's inDungeon at **0x4BE6** (the loaded code tests
es:[di+0xE6] against 0 in 20 places; 1 in Kalaman), so that condition holds; poking each of 0x4BD0-0x4BFF that read 0
to 1 didn't make Down step at the waiting PRESS (lab epoke.py), and the one test of 0x4BE6 against 1 (0x3E62F, linear,
in memory) is a wall-table routine. The missing condition is outside the bank (the interface byte or another DS
variable): next, find the menu's select call in the loaded code. Also from the loaded code: **the sky's hour test**,
es:[di+0xC9] (the hour) against 14 at 0x48500: below it the next blit is skipped (jb 0x48530), from 14 a second picture is drawn over the first, as ours now does. Pools' SelectPrevNextChar skips no one (so the three at 0 HP don't explain
it). (2) After the original's save the camp asks QUIT TO DOS YES NO with NO lit: Right lit YES and Enter quit (a lab
lesson; ours' camp SAVE not compared there). (3) The bazaar's alarm (0x4C08 1, 'AT LEFT THE FABRIC WALL IS SLASHED
OPEN.' in the lanes) and the way south after the kidnappers: the next step.

**The way south, the note, the bazaar centre; Esc in move mode, still pictures, MEMORIZE (Combat 217, lab combat217;
the original on :90, a new original save B (two versions: dkgameB 3,15 after the note and FIXes, dkgameB2 5,6 at
14:05), the old B in combat217/bak; ours on dkgameB / dkgameB2 with `dkwinF.sh`):** **The kidnappers' trail** is
ECL1.32's table of slashed walls (0x9D22-0x9DC3, one row per x, `ON_GOTO [C04B]` with x 0 at the last row 0x9DB7, a
direction per y, 4 for none): the slashes are pairs ((1,4) S / (1,5) N, (2,5) E / (3,5) W, ...); the step script
(0x96BA) prints AHEAD / AT LEFT / AT RIGHT THE FABRIC WALL IS SLASHED OPEN. for the square's slash unless it is
behind. **The events by the square's value v** (`ON_GOTO [7F79]` at 0x8334, 0-based): by day (0x4BFD 11, set from the
hour by 0x9AEA: below 14) v as it is (v 1 as 12); from 14:00 (0x4BFD 8) v below 17 one on, so 6,6's v 12 is the bazaar
centre (0x8822) only from 14:00 and a shop by day (0x87CD; with 0x4C0D set, the vandals). **Walked and compared**
(slot A, 2,3 E, to 1,4 and through the slash, cutting south through four stalls (CUT THROUGH? YES) to 3,15): v 32's
0x9678 with 0x4C4C 1 and y 15: A PASSING WOMAN DROPS A NOTE. YOU PICK IT UP., JOURNAL ENTRY 58, MEET THE KIDNAPPERS
IN THE BAZAAR TONIGHT. (0x4C4C 2, read in the original's bank): 33 frames equal outside ours' mini-map (QoL).
**FIX at 3,15** (v 32: no interruption): 14:27 -> 00:42 again, the HP by the dice. **The bazaar gate** (5,13, wall 5)
by day: KNIGHTS GUARD THE BAZAAR GATE., then with the alarm on 'SEEMS THE KIDNAPPERS GOT AWAY. SORRY.' and THE BAZAAR
IS BACK TO NORMAL. (0x4C08 0); from 14:00 with the alarm on THE GATE IS LOCKED.; a stall cut by day sets 0x4C0D
('VANDALS! THIEVES!' at the stalls after). Rest inside the bazaar: 'GO TO AN INN!' every 25-75 minutes (seen eight
times); the clock was poked to 14:05 (0x4BC7-0x4BC9) and the state saved as B, so both start alike. **From B** (5,6
N, 14:05): E to 6,6, THE BAZAAR CENTER. WAIT HERE? YES, TIME PASSES... (20:06), OUT OF THE GLOOM SAIL BLUE DRAGONS...
AND A RED DRAGON HOLDING A MAN. (the sprite), PICTURE 5 and RUN LISTEN ATTACK; LISTEN: THE MERCHANT SPEAKS, GIVE HIM
THE SLEEPSTONE? YES: HE TAKES THE STONE., PICTURE 24, A MOCKING LAUGH! 'YOU SHALL NOT TELL! GET THE STONE!', VEXED, THE
MERCHANT SAYS, 'CROOK! VIN...' AND VANISHES!, EVIL ATTACKS. and the fight: every page equal after two fixes. **Two
fixes:** (1) **Esc leaves move mode** (game.json move_escape_leaves; f/n0, f/t0 twice; Pools explore.pas MapMainMenu,
read only: "until Exit or Escape"; Silver's MenuHorizontal makes Esc no key, so Silver keeps it): ours stayed in
EXIT. (2) **A PIC's frames turn only with the save's animation bit** (menus animation_from_save): the original held
PIC 5 and PIC 24 on their first frame through every shot (f/W0, W10, X10, X20, Z10, Z20, ZB0, ZC0; frames of 0.2-0.4 s);
its DS:0x8C54 (animation) and 0x8C52 (pictures) are 0, loaded from the save's cell 0x4BFF (pictures x 2 + animation)
by the code at linear 0x2A6A5 (`les di,[8C2D]; mov al,es:[di+FF]; shr ax,1; mov [8C52],al` and `and al,1; mov
[8C54],al`, as Silver Blades' saveload.pas); the picture loader tests 0x8C54 (0x410CD); only the new game's init
(GAME.OVR 0x1B5F1) sets both to 1, and DKK's ALTER has no PICS. Ours turned the frames (Pool's menu rule); now frame 0
(ours' load already reads the cell: ours' PICS_CELL 0x49FF is game 0x4BFF). The camp picture is still in both.
**Open:** the fight's opening (the first member: AXEL there, MOONSHINE here, the initiative's dice; the field's camera
and the foes' places differ, as the patrol fight's), the dragons' branch (NO: three dragons) not taken; the original's fight run by QUICK ended on the start menu (the pages between not kept: not compared).
**Camp MEMORIZE now opens** (party_member.gd slots / top_level from the .WIZ: spells_file slot_lists [0, 3]): from slot
F BAND AIDA's list equals f/R0 (216) outside (a) **the SPECIAL group** (the original's list starts SPECIAL / BLESS and
the box adds '   SPECIAL : 1': the gods' special spells, unbuilt for Champions too: open; **its rule, seen twice**: the special spells are START.EXE's class 2, level 0 (101-107: PROTECTION FROM EVIL 10' RADIUS, SILENCE 15' RADIUS, DETECT MAGIC, REMOVE CURSE, BLESS, CHARM PERSON, BURNING HANDS); BAND AIDA knows 104, 105, 106 (.WIZ 0x49 + id) with 104 and 106 memorized: the list's SPECIAL group holds only BLESS and the box '   SPECIAL : 1'; BOO BEGONE (the original's slot B, f/sq5) knows only 102 and has it memorized: no SPECIAL rows, '   SPECIAL : 0' after '    CLERIC : 0  3  2  0'; SIR LOIN knows none: no SPECIAL line. So a special slot per known special spell, the group lists the known ones not memorized, and the line shows whenever one is known; to build: the list, the pick's count, the rest and CAST's list), (b) the title name's colour
(SIR LOIN's cyan as ours, BAND AIDA's magenta: two samples don't give the rule) and the moons. Fixed with it: the title
SPELLS IN GRIMOIRE (GAME.OVR 0x26982), the box from row 18 with START.EXE's twelve-character labels (0xE466 '
Cleric :', 0xE47A '     Druid :', 0xE48E '   Special :', 0xE4A2 'Magic-User :', 0xE4B6 'Bonus      :'), no name or
CAN MEMORIZE:, and CHOOSE SPELL:MEMORIZE (the menu at column 13). START.EXE also has '<name> cannot memorize any
spells' (0xE4CA; ours' fighter gets nothing, not seen in DKK). **The lit member at Kalaman's PRESS, ruled out:** DS:0000-FFFF after loading the outpost's E and I and Kalaman's A and B (lab combat217 ds/, dsdump.py): 23 bytes equal in each pair and different between them; at Kalaman's TIME PASSES... PRESS (slot B, 6,6) Down didn't step as it was (control), nor with any one of the 14 non-pointer bytes set to the outpost's value (DS:0xC078 2 -> 1, the word the new game's init zeroes beside the start square 0xC073-0xC075; 0xC606, 0xC607, 0xC609, 0xC60A, 0xC60C, 0xC694, 0xC695, 0xC6D4, 0xC6D5, 0xC714, 0xC715, 0xDB6C (the block: 36 / 32), 0xFDE4, 0x8C48; dspoke.py). Still open: a positive control at the outpost after a LOAD (the outpost's PRESS squares, v 13 at 9,4, 5,5, 9,9, aren't on a path from slot E's 10,8 upstairs in geo36.txt), then the condition in the loaded code.

**The EVIL ATTACKS fight, its pages, Ariela's headquarters (Combat 218, lab combat218; the original on :90 restarted
with `START.EXE X Helm` (dk.conf; the old in combat218/dk.conf.bak) for its own victory key; a new original slot C (the
old slot C in combat218/bak/SAVE_before), ours on combat218/dkgameC):** **The opening field** (slot B, 6,6 from 14:05:
WAIT HERE? YES, LISTEN, GIVE THE STONE YES): three runs of the original opened on one view, the party's head (SIR LOIN)
at its centre, with AXEL GREASE (combat217 f/ZE0), LUNA TICK (f/b11) and BAND AIDA (f/xs) lit off-centre; ours centred
on the lit member. Now Curse's view and facing rules (game.json curse_facing; Talonius' Pools combat.pas and cbtmap.pas,
read only: the turn start's DisplayMapViewCentered(2), the leader - 3 at the start, MakeAttack's facing as Curse's): the
field equals the original's outside the two lit cells (the first member is the initiative's dice). **All QUICK**
(Alt-Q) lost twice in the original (the knights close in, a BLACK MAGE's HOLD MONSTERS: f/q1, f/s1); ours won (dice).
**The lost fight's page** (f/q2, f/s2): the window frame, THE MONSTERS REJOICE FOR THE PARTY / HAS BEEN DESTROYED from
row 5 and PRESS ANY KEY TO CONTINUE, no THE END! (game.json rejoice_title false; Pools postcbt.pas), then the start
menu (f/r0, CREATE NEW CHARACTER lit; ours goes to its own start menu by way of the title: ours' menu is ours). Ours'
mini-map box also stayed over the page (main.gd: the automap's gate skips the lost page, every game). Ours' forced loss
(lab srcL) pixel-equal to both. **Won** by the game's own **Alt-X** ('The Gods intervene!', GAME.OVR 0x22C00; it tests
ParamStr(2) against 'Helm', DS:0xDB8E; Pools' VictoryCheat): CONTINUE BATTLE? NO, THE PARTY HAS WON. EACH CHARACTER
RECEIVES 6225 EXPERIENCE POINTS. THE PARTY HAS FOUND TREASURE (f/w0), the treasure page (f/w1), THERE IS STILL TREASURE
LEFT ... (y3_0), EVERYONE HAS FLED. (y3_1) and move mode again (y3_2); ours (lab srcV, a killfoes hook) equal outside
the mini-map after **the can-level-up byte** (LUNA TICK magenta on the treasure page there, cyan here): Pools'
CanLevelUp after every experience award (postcbt.pas, eclvm.pas GIVE_EXP; scripts/combat/level_flag.gd, game.json
level_up_table): DKK's totals in START.EXE's unpacked image, **eleven rows of 204 bytes from 0x13320, 17 totals (levels
2-18, -1 past the cap)**, Champions' row order (good clerics 4,000, neutral 3,000, fighters 2,001, Crown, Sword, Rose,
rangers 2,251, White Robes, Red Robes, thieves 1,251) and an eleventh row 2,751 ... (the paladin's, by its totals;
unseen); the row by the god, robe and order bytes (DKK 0x23, 0x24, 0x22). lab combat218/lvl.py: every member of slots
A-J equals its loaded byte by this rule but LUNA TICK (0 loaded with 251,541 XP, a level 7 Red Robe at 200,000: stale;
slot C had 1). Race caps not read. **The RUN branch** (RUN at RUN LISTEN ATTACK: 'GET MORE COURAGE!', back to the
walk, f/a0-a12): equal. **Ariela's headquarters** (v 29 at 15,3, 0x90AB; slot C: 12,5 E at 09:00, 4C4C 3 after the
fight): SHUT FOR THE NIGHT. (the loaded day flag 0x4BFD 8), KNIGHTS GUARD THE BAZAAR GATE., east to 15,5 'CITY
COMMANDER / KNIGHTS OF SOLAMNIA', north: A BURLY MAN GREETS YOU., JOURNAL ENTRY 10, 'WHAT NEWS?' DO YOU TELL OF SIR
KARL? YES 'THIS IS GRAVE.', DO YOU MENTION THE DREAM MERCHANT? YES (4C4E 1), 'I KNOW OF HIM,' ARIELA SAYS., the
pavilion, the gaunt-faced man, JOURNAL ENTRY 19, 'GOOD LUCK., RETURN WHEN YOU HAVE NEWS., YOU ARE SHOWN OUT. (to
15,5); back in: 'WE HEARD OF THE MERCHANT'S ESCAPE. ODD! WILL YOU GO TO HIS SHOP IN VINGAARD?' YES (4C4C 4), GOOD LUCK
...: 30 frames (f/G0-G4, H0-H24, run twice in the original) equal outside ours' mini-map. **Open:** one pixel of the
view at 6,6 by night (screen 70,59: a star's centre light magenta in the original, light cyan in ours; f/a1, a3,
y3_1 and combat217 f/T2; not in SKYGRND 1's picture as decoded); the dragons' branch (NO); 0x921E ('WE MUST SAVE HIM',
only with 4C4C 1); the Vingaard shop (4C4C 4 on).
**MEMORIZE's SPECIAL group, built (Combat 218, Combat 217's rule; camp_screen.gd _specials_known, game.json
special_spells):** BOO BEGONE's page (combat217 f/sq5) pixel-equal, BAND AIDA's (combat216 f/R0) equal outside the
moons (taken after FIX's rest); with them **the title's name in the roster's colour** (magenta with the can-level-up
byte: BAND AIDA 1, BOO BEGONE 1 magenta, SIR LOIN 0 cyan; Pools charhlp.pas DisplayCreatureName) and **no rope under
the title** (menus memorize_title_rope false). **A special's pick** (slot C, BAND AIDA, f/S11, S12): the list is built
again without it, the light kept on its row (1ST LEVEL's BLESS), '   SPECIAL : 0'. **The pending page** (f/T0):
SPELLS TO MEMORIZE (words spells_to_memorize), SPECIAL / *BLESS, row 24 'SPELLS OK?' KEEP EXIT with KEEP lit; KEEP back
to MAGIC with MEMORIZE lit (U0); MEMORIZE again opens on this page (U1); its EXIT drops the picks and opens the list
with its light on the 11th row (V0) (menus memorize_keep; Talonius' Pools camp.pas CampMemorizeMenu, magic.pas
SpellSelection 5, read only). **MAGIC's REST then offers 00:04:15** (f/W10): a level-0 spell counts as level 1, as
Silver Blades' (spell_table memorize_min_level 1; Pools' CampSpellPrepTime would give 0). Ours' frames S4, S11, S12,
T0, U0, U1, V0, W10 pixel-equal. Not seen: the rest itself (the bazaar's 'GO TO AN INN!').
**Pools' to-hit by difficulty: not in DKK** (Combat 218): Pools' AttackRoll shifts the party's roll by the difficulty
(+2, +1, 0, -1, -2 for 1-5; fxengine.pas, read only), but DKK's code reads the level cell (bank offset 0x1F4, ECL
0x4CF4) only at LOAD_MON's HP scaling (GAME.OVR 0xD06; memory 0x35309) and ALTER's LEVEL (0x105E7; memory 0x2CB0F),
none in START.EXE's image: no shift, as ours. **The fight's clock:** a minute a round as Pools' EndOfRound, ours'
main.gd already; the won-at-once EVIL ATTACKS fight took one minute in both (20:06 to 20:07, f/y3_1): the patrol's and
the pavilion's minutes differ by their rounds (dice).
**The lit member at Kalaman's PRESS, two more negatives** (Combat 218, after LOAD C at 12,5: SHUT FOR THE NIGHT. in
move mode with Up, Left, Down (f/P1-P7_1), KNIGHTS GUARD THE BAZAAR GATE. with Down twice (f/Q3_0, Q3_1): SIR LOIN
kept). Pools' WAIT_KEY (eclvm.pas EclContinuePrompt -> eclmenu.pas MenuHorizontalCharacterSelect, read only) steps the
member only for an extended key, off the area map and with zone0's in-dungeon byte 1: DKK's 0x4BE6 is 1 here, so not
that. Still open: the positive control after a LOAD at the outpost.
**The lit member at a PRESS, found (Combat 219, lab combat219):** the positive control holds: LOAD E (the outpost,
10,8 E), walk to 9,9's A PLAIN HOME.: Up lit LUNA TICK, Up MOONSHINE, Down LUNA TICK (f/oq4, pc0-pc2). The bank's
cells unique to the outpost (slot E against Kalaman's C and Vingaard's live bank) gave **0x4CF7** (1 at the outpost and
on the map of the lands, 0 in Kalaman and Vingaard); poked to 0 at the same prompt Up held twice (f/pz0, pz1), back to
1 it stepped twice (f/p10, p11). The cell is the scripts': ECL1.17 (the map of the lands) writes 1 at its init (0x8014)
and 0 at 0x94A9, the GOSUB before every place's NEW_ECL; ECL1.16 writes 1 at 0x8189 (the start). So a place entered
from the map holds 0 and never steps; the outpost, reached from the start without the map, holds 1. It is ours'
overland_walk flag (ours keeps DKK's bank 0x200 lower: 0x4AF7). Ours now steps only with it 1 and off the map of the
lands (game.json menus press_steps_cell; main.gd _press_steps_here; the map-of-the-lands half from Pools'
MenuHorizontalCharacterSelect's area-map test, unseen). Ours' frames: the outpost's oq4, pc0-pc2 pixel-equal;
Vingaard's sign (below, f/w2) held as the original's.
**Kalaman's sivak ambush, the way to Vingaard, the dream merchant (Combat 219, lab combat219; the original on :90;
new original slots G (Kalaman 15,5 N 09:07 after the HQ's two visits, 0x4C4C 4), H (Vingaard 9,14 W at the shop's
door, 21:55), I (the map of the lands at Vingaard Keep 11,9, 21:09), J (Vingaard 1,1 after the dread wolf), D (the
merchant's camp after his account, 22:02), F (Vingaard 4,8 E, 22:29, before the candle); the old ten in
combat219/bak/SAVE_before; ours on combat219/dkgameG, dkgameI, dkgameH):** **The sivak ambush** (0x4C4C 4): an
event-16 square (15,8 from 15,5: Right, Right, Up x3) runs 0x8B88 by day (0x9AEA sets 0x4BFD 11 from the hour; 11
skips the event remap at 0x830C), so one step in four is CITIZENS STROLL IN THE LANE. before the 0x4C4C test (ours
strolled once in two runs, the original fought twice: dice); else 0x8D26 SIVAKS WAIL, 'GET THE STONE!' (no WAIT_KEY:
gone before a frame) and the fight (0x93BA: LOAD_MON 33 x 7, 72 x 4, 67 x 1), then 0x4C4C 6 and EXIT. The field
pixel-equal but the first member (dice; f/L7); won by Alt-X / ours' killfoes: 5,258 XP, the treasure page, STILL
TREASURE LEFT and the walk at 15,8 S 09:11 pixel-equal (f/ax1-ax5). **Out of Kalaman** (18 steps to 6,15 S: LEAVE
KALAMAN? YES; DO YOU ENTER? NO) and on the map, the position poked to 12,9 (0x4BC3/4, ours' 0x49C3/4), one step west:
YOU ARE AT THE ENTRANCE TO VINGAARD KEEP. DO YOU ENTER? (ECL1.17 0x84E1, NEW_ECL 33): the LOAD of I, the step off and
back, YES, YOU STAND ON VINGAARD'S MAIN STREET. pixel-equal but the star pixel (f/v3-v6). **Vingaard (ECL1.33, GEO1
block 33; ON_GOTO 0-based, as MENU_HORIZONTAL's DREAM SLEEP NOTHING shows):** 0,1's sign A TWISTY ROAD TO THE EAST.
and the woman (YES: 'SOME ADVICE.', JOURNAL ENTRY 1); 1,1's event 37 (0x95E9): with 0x4C4C 3-6 (and not PEOPLE
HURRY PAST., 1 in 7) 0x4C4C 7 and THE FELL DREAD WOLF SPEAKS! 'MINIONS! REAP MORE DEATH KNIGHTS INTO SOTH'S SERVICE!'
and a fight (0x9A7E; won: 2,137 XP, THE DREAD WOLF VANISHES!): every page pixel-equal (f/w0-w54, d0-d2, dx2-dy4) but
the star pixel and the fight's first frame: the same formation, ours' view three columns east as ours lit SIR LOIN
first, the original LUNA TICK and recentred on her (two runs, f/d3, r3f: Curse's view rule, the dice). **The dream
merchant** (8,14, event 34, 0x8BC9; walked by geo33 past the training hall, a gang 'KNOW YOU A MAN IN DARK ROBES, NAMED
SEBAS?' NO: THEY LEAVE.): 'AH. FRIENDS FROM KALAMAN. YOU WONDER ABOUT THE SLEEPSTONE?' YES, 'I HAVE IT HERE.', THE
DREAM MERCHANT HOLDS UP THE STONE., 'SLEEP AND YOU WILL HAVE THOM'S DREAM.', then (ADD 1 to C04B, PROGRAM 9) the camp
at 9,14: pixel-equal (f/s0-s5). **Three fixes there:** (1) **REST's Enter takes the lit word** (MINS lit from the
camp's light; Enter kept 00:00:00, f/t1; Pools' CampRestMenu): ours took it as Pool's R and went back to the camp
(camp_rest enter_takes_lit). (2) **An interrupted rest** (H, A: one hour, REST: YOU AWAKE SCREAMING FROM A NIGHTMARE!
SIR THOM'S DREAM!, JOURNAL ENTRY 7, the on-rest-interrupted entry 0x80EE): the original draws the street at 9,14 W
under it and an empty box after; ours kept the merchant's picture, 8,14's indoor view and the journal's line (Pools'
EnterCamp redraws the interface before entry 4 and the map view after; camp_rest interrupt_redraws). (3) **Back in**:
'WE MEET AGAIN.', DREAM: THE MERCHANT EXPLAINS THE DREAM., JOURNAL ENTRY 12, 'SO START AT THE CANDLE, AND FOLLOW THE
RED DOORS.' (0x4C53 3, GIVE_EXP 50,000), the camp again (f/x0-x5 equal); the camp's SAVE D: QUIT TO DOS in light
magenta, NO back with SAVE lit, EXIT on the street at 9,14 W (f/y1-y4); ours drew Pool's yellow, lit VIEW and kept 8,14's
view (menus quit_prompt_colour, quit_back_on_save; the stale view now goes at every game's camp exit, P63's rule).
Ours' frames s0-y4 pixel-equal after. Ours' camp SAVE page (the slot list) is ours' own. **Next on the path:** the
dream's walk: 4,9's LIT CANDLE (event 7) left southward sets 0x4C0F 1 (0x822D); each move then reads the wall ahead
(0x4C05) in 0x9D6B: kinds 5 and 14 go on (0x833E: FAINT SOUNDS, WHISPERS GET LOUDER, 'DEATH AHEAD!', 'STOP.', 'IN THE
DOOR AT RIGHT!' by 0x4C15), 4, 7, 9, 11, 13 end it (WHISPERS FADE AWAY.); the hiding man at an event-35 square (11,11 or
11,15; 0x9155 by the move count 0x4C06 against 0x9D60). The original left at 4,10 (the candle seller, NO) with
0x4C0F 1; slot F is 4,8 E before it. **The star pixel, fixed:** screen 70,59 is the night block's (SKYGRND 1, 88x44)
pixel 46,35, light magenta (combat218 sky_1_0.png: the original's 9x7 neighbourhood matches there, 61 of 63); ours
took colour 13 as clear in every backdrop picture, so the day picture's light cyan showed through. Pools' DrawBackdrop
blits the sky with flag 0 (opaque); ours now draws the night block whole (dungeon_view.gd; the day and indoor
pictures keep the old rule, nothing seen there). Vingaard's night frames w0-dy4 and Kalaman's day walk L2-L6
pixel-equal after.

**The dream's walk, the hiding man, the High Clerist's Tower (Combat 220, lab combat220; the original on :90; new
original slots B (Vingaard 9,0 S in the walk, count 3, after the second bar), C (12,10 S, count 9), E (15,3 W at the
west exit after the hiding man), A (the map of the lands at 2,8, the tower, poked from Vingaard's 11,9 with 0x4C39 0),
J (the tower 11,3 E after SIR DURFEY's join, game speed 0); the old ten in combat220/bak/SAVE_before; ours on
combat220/dkgameB):** **The walk's rules (ECL1.33):** the move from 4,9 facing S with 0x4C53 3 sets 0x4C0F 1 and zeroes
0x4C06 and 0x4C15 (0x822D: the position before the step); then each move reads the wall ahead (0x4C05) in 0x9D6B (base
0x7FFE: 0 0 0 0 2 1 0 2 0 2 0 2 0 2 1 0): kinds 5 and 14 count (0x833E: SPRITE_START 98, the red door, then the
4C15'th of FAINT SOUNDS x2, LOUDER, DEATH AHEAD, LOUDER, STOP, LOUDER, IN THE DOOR AT RIGHT, LOUDER; before the
step), 4, 7, 9, 11, 13 end it (WHISPERS FADE AWAY., 0x4C0F 0), any other kind does nothing. The hiding man stands on
the event-35 squares **12,11** and 11,15 (combat219's README said 11,11) when 0x4C06 equals 0x9D60[0x4C57] (9, 9, 10,
10). Vingaard wraps (9,15 S steps to 9,0); 23 doors count, more than combat219's list (`walk.py` lists them and finds
a path: 31 steps, 9 doors, from 4,10 to 12,11). The walk's two bars (5,11 and 9,0) are forced and fight one time in
three at night whatever the choice (0x8895: RANDOM 2 against the choice; LEAVE too; the original fought at both: Alt-X).
**Compared:** the candle, the seller, FAINT SOUNDS and the first bar from F (f/a0-c0 equal; after the bar only the clock,
the original's fight took a minute); B to C, 37 frames (r0-w9), then the hiding man from C, 17 frames (z0-C0: A DOOR
IS REVEALED!, PICTURE 86, TALK, GOOD, YES, YES, SIR LOIN, journal 66, 25,000 XP, GO NOW), the walk's end from B (9,1 S,
kind 4: E0-E4), leaving Vingaard from E (YOU ARE ABOUT TO LEAVE. CONTINUE? YES, the map's ENTRANCE TO VINGAARD KEEP:
N3-O0), the tower from A (YOU ARE AT THE HIGH CLERISTS TOWER., the council knight, the tour, the crypts: a10-a26),
its first fight (b1: the field equal but the lit member, dice), the won pages and DURFEY's join (c1-c4, d0-d1), and
slot J loaded (g92): **all pixel-equal after five fixes.** (1) **A step drops the on-move's figure (every game):** the
red door stayed in ours' view after the step when the square's event exits without clearing (events 36, 41); the
original draws the new square's room with the text kept (f/v2, w6, w9; all four rebuilds' GameLoop redraw the map view
after ResolveMovement). (2) **CLEAR_TEXT_EXIT draws a script-moved square:** the hiding man moves the party to 12,12
(ADD, CALL 0x2DCB), shows PICTURE 86 and moves it back (SUBTRACT) before CLEAR_TEXT_EXIT; the original draws 12,11 S
(f/C0; a turn and back gives the same view, f/D1), ours kept 12,12's (Pools' EclRedrawExit: UpdateEclDisplay redraws
while a picture or figure is up). (3) **DELAY is a fixed 600 ms, text types at speed x 3 ms** (the tour's steps 0.55 s
apart at speed 0 and at 5; the 39-letter text 0.63 s longer at 5; Pools' EclDelay Delay(600), textrend gameDelay x 3;
game.json delay_ms, typing_ms); ours had Pool's speed x 225 ms, and at the saves' speed 0 ran the tour at once.
(4) **Monsters from MON1 on every disk** (ECL2.48's LOAD_MON 1 and 17; DKK ships only MON1: game.json monster_file);
ours read MON2CHA, found nothing and won at once. (5) **A join keeps the lit member** (NPC_ADD 74, SIR DURFEY on row 10
in light cyan, SIR LOIN lit after the script and after a turn: npc_add lit_kept). And ours' mini-map (QoL, every game)
repainted its old rope over the seventh row's AC and HP after the join (the frame's cells now cleared each paint).
**Next on the path:** the tower's crypts (ECL2.48's events 2-14: the crypts torn open, the hordes, OFF LIMITS gates,
YOU DESCEND WITH OTHER KNIGHTS; random undead after ten quiet steps, 0x8ADD) from slot J.

**Vingaard's card game and the other first pages (Combat 227, lab combat227; the original on :90 from slot E; ours on
combat225's gameR):** ECL1.33 disassembles whole with `ecldk.py --pools` (DKK's YES/NO and the rest are Pools'
opcodes). The ON_GOTO at 0x842B (0-based): 13, 16, 18-21 the training hall (0x85C9), 17 the candle (0x871A), 22 Sebas
(0x875D), 23 the bars (0x884D), 24 the temple (0x890B), 25 the inn (0x893A), 28-32 the shops (0x8A14), **39 the traders
(0x99AC: 2,0 and 5,1)**, 40 and 14-15 nothing (0x8BC8). **The traders** (5,1 from 5,0 facing S, 0x4C0D 0; the visit sets
it 2, so the next is EMPTY.): TRADERS PLAY CARDS. BUY A HAND FOR 5 STEEL? YES, WHO WILL BUY?, the buyer pays 5
(0x9CC6), RANDOM 100 above 49 loses (YOU LOSE IT ALL., then the question again); **a win first shows an empty PRESS
BUTTON page** (the WAIT_KEY under the skipped PRINT), then YOU WIN! YOU'VE GOT 10 STEEL. WHAT DO YOU DO STAY IN / CASH
OUT; after STAY IN a win keeps the last YOU WIN text over PRESS BUTTON (f/h7w1); CASH OUT adds the pot to the buyer
(SIR LOIN 1,340 to 1,350) and leaves EXIT with the text cleared (f/t31); past 120 the traders quit (0x86ED, not
reached). Ours: every page equal but ours' QoL mini-map (oursC c0-c6c, oursD d0-d2 against f/r31, r40, r41, r52, r53,
h7w1, t31, g1). **First pages, equal but the mini-map** (f/e* against oursE): the candle (4,10 from the east: 'WELCOME.
BUY A CANDLE?'), the temple (2,5: A TEMPLE. NEED HEALING?), the inn (15,2: ROOMS COST 4 STEEL), the hall at 5,6 and at
10,4 (from the east and from the south), 8,14's 'WE MEET AGAIN.', 12,11 (event 35) nothing. Lab note: combat224's
dspoke.py leaves the old square byte (DS:0xC077), so the first step can raise the old square's YOU ARE ABOUT TO LEAVE;
after a NO there the next square's event did not run once (10,4, f/e13c3, not again with 0xC077 poked: e13h1), so a
poke writes 0xC077 too. **The shops** (0x8A14; events 28-32 by their doors: STOUT SHOES 18 STEEL, FINE BREAD 3, THICK
BLANKETS 12, TRUE ARROWS AND POTENT SLINGS and WEAPONS with SHOP 2 / 3): every first page, both SHOP menus and the
weapons' BUY list equal (f/s28_1-s32b0 against oursSh, oursSh2, oursSh3). **The inn** (15,2 YES): 'FIRST, CURSE
TAKHISIS.' DO IT?, 'SORRY, BUT...', JOURNAL ENTRY 47, WHO WILL BUY?, 'LAST DOOR ON LEFT.' equal (f/t25y0-t25z0).
**The temple** (2,5 YES: COMBAT's healer arm), two fixes, each seen on two runs: the script's A TEMPLE. NEED HEALING?
stays on row 17 over HEAL VIEW POOL APPRAISE EXIT (f/t24y0, t24c0; game.json temple open_keeps_text, Champions'), and
VIEW opens the sheet on ITEMS and Esc comes back on HEAL (f/t24c1, t24c2, t24r1, t24r2; menus first_word_on_open
temple_view, temple_back); ours had cleared the box and kept the shared light (TRADE, then APPRAISE). After: t24y0,
t24c1, t24c2 pixel-equal (oursT24f). **The temple's HEAL page differed (built by Combat 228, below):** the original's is Pools'
HealMenu (Talonius' Pools temple.pas, read only): "<NAME>, HOW CAN WE HELP YO" on row 1 (the game's own string: AXEL
GREASE's is 31 characters, f/th42; SIR LOIN's f/th1), the eleven cures on rows 3-13 (CURE BLINDNESS ... HEAL, NEUTRALIZE
POISON, RAISE DEAD, REMOVE CURSE, STONE TO FLESH, **RESTORATION**; no EXIT line), the member and HP on row 19, HEAL
EXIT; free (SIR LOIN's 1,360 steel kept) with Pools' question (IS NOT BLIND. CAST CURE ANYWAY? YES NO, f/th20).
Ours draws Pool's page (the title at col 1 with YOU?, the list from row 4 with EXIT, no HEAL, no RESTORATION, no row
19; oursTH/th1). Champions' temple settings (free, exit_row, title_rule, cures) cover most of it; RESTORATION's cure
and the title string need code. Not compared: Sebas' hideout, the shops' buying.

**The temple's HEAL page, built (Combat 228, lab combat228; the original on :90 from slot E at 2,5, poked in memory; ours
on combat228/gameW, combat225's gameR with the same pokes):** Pools' HealMenu (Talonius' Pools temple.pas, magic.pas, read
only), seen cure by cure: the wound cures and HEAL work at once and say nothing (SIR LOIN 50 to 58 by CURE LIGHT WOUNDS,
f/c0; 58 to 90 of 94 by HEAL, all but a d4, f/d3), the HP on row 19 magenta below the maximum; CURE DISEASE asks nothing
(its line is gone at the saves' game speed 0, f/e_q*); a cure not needed asks: IS NOT BLIND. (combat227 f/th20), HAS NO
LOST LEVELS. (g1), IS NOT STONED. (j1), CANNOT BE RAISED. for a dead Qualinesti elf (m0) with CAST CURE ANYWAY? and NO
lit; NO leaves the shared light on EXIT (f/j3) so the next Enter leaves the page with VIEW lit (j4); Esc keeps the light
(HEAL lit after, k0, l0, q0); the page opens at its top each time (j10, k2). **RAISE DEAD** on a poked half-elf: HP 1,
CON 18 to 17 (both bytes), the maximum HP kept (33), again 17 to 16 kept (Silver's rule would cut one: Pools' spell has no
cut) (p0, r0). **RESTORATION** with SIR LOIN's old knight level (the record's 0x4D + 7) poked 8: knight 8, highest 8, XP
407,990 to 425,000 (the level's), base THAC0 46 to 47, the saves and maximum HP kept, the old level kept (i0). At the
temple's menu Up steps the member and Home does nothing, Enter takes the lit word (plain_menu). Ours: game.json temple
heal_page (title, list_row, prompt, peak_levels_at, old_xp_at, old_hp_at, con_base_at), free, plain_menu, the eleven
cures; temple_screen.gd pools_cure. After: f/b0, c0, g1, l1 (LUNA's page), j4, k0 pixel-equal to oursW w0, w1, w5, w8,
w7, w10 but HP from the dice and the party list's HP; the saved F: SIR LOIN knight 8, 425,000, THAC0 47, saves 10 11 12
12 13; LUNA TICK OKAY, HP 1, CON 17 17, max 33: the original's. Not seen: CURE DISEASE's and REMOVE CURSE's lines (seen
by Combat 229, below), a real blindness, curse, poison or stoning (no save has one), RESTORATION's HP
back (old maximum 0x6A is 0 in every save).

**Vingaard's other pages (Combat 230, lab combat230; the original on :90 from slot E, `oent2.sh` with bank pokes; ours on
combat225's gameR):** **event 33's TOUGHS** ([4C57] 2, 8,11 from 9,11 W): TOUGHS LOITER HERE., the leave question, NO
fight set 4 (f/t_1, t0, t1 equal but the mini-map and the first to act). **Its random second visit** ([4C10] 1): RANDOM 5
is 0..5 (Pool's GAME.OVR 0xF7A and Talonius' Pools EclRandom, read only); the original gave A WORKROOM., TOUGHS, MEN, the
priests' fight and EMPTY. across ten runs (q.log; with [4C57] poked to 9 no WORKROOM in five, as 1 in 6 allows). **Event
38 at 1,0** (MEN BLOCK YOUR WAY, entered from 1,15 S across the map's edge: 1,0's north barrier is 1, so the original
wraps; f/a_1): NO, 'THEN LEAVE.' DO IT? **lights YES again** (f/b0, a second run c0), ours kept the NO just taken: fixed
(ecl_vm.gd YES_NO sets the shared light to YES; Talonius' Pools menucore.pas YesNoMenu, read only); YES there moves the
party back to 1,15 (b1 equal); YES at the first question: RANDOM 1, 'GO AHEAD.' (d0, e0) or 'WAIT. TO PASS COSTS YOU 120
STEEL.' PAY? (g30), both equal; PAY? NO: THUGS ACCOST YOU! and fight set 3: the arena's 1,250 cells and the fourteen places
equal slot for slot (places_thugs_*.txt, arena_thugs_*.txt; k0 the first to act the dice's). **Event 0 at 13,5** (a refused
step: 13,5 is walled in): A SIGN SHOWS A TWISTY ROAD TO THE EAST., A WOMAN ASKS, 'NEW IN TOWN?', NO 'NEVER MIND.' (h_1-h1);
YES 'SOME ADVICE.', THIS IS RECORDED AS JOURNAL ENTRY 1. (j0-j4): equal but the mini-map. **Events 12 and 26** (A WORKROOM.
at 1,3, A PLAIN ROOM. at 12,0): equal. **The dread wolf's win** (its foes poked to 1 HP, the party on QUICK; ours by
`autowin`): THE PARTY HAS WON., 2,137 XP each, THE PARTY HAS FOUND TREASURE (zs0 equal), VIEW TAKE POOL EXIT, EXIT: THERE IS
STILL TREASURE LEFT with NO lit (zu0 equal); **YES brings the menu back with EXIT lit** (zu1; Enter then takes EXIT again,
zu2), ours lit VIEW: fixed (game.json loot ask_yes_keeps_lit; Talonius' Pools postcbt.pas LootMenu keeps the menu's own
choice, read only); NO: THE DREAD WOLF VANISHES! (zu3 equal but the clock: autowin fights no rounds). Not compared: event
41's WOMEN PASS YOU IN THE HALL. (3 in 151), 'BRING MORE COURAGE NEXT TIME!' (a lost fight). **Also fixed:** every Death
Knights event fight opened with a SCRIPT ERROR (the footprint cursor asked the fight for its squares before it existed;
combat_screen.gd, Combat.cells_at); nothing on screen changed.

**Vingaard's street (Combat 230, lab combat230):** a square's byte without bit 7 runs event byte & 127 too, so every
street square (37) runs event 37 (ECL1.33 0x95E9): 1 in 8 PEOPLE HURRY PAST. (seen in both), else a count [4C09] against
RANDOM 75 at night (150 by day) brings A GANG STOPS YOU. With [4C09] poked to 200 (1,1 facing N, a refused step): the TOLL
GATE (120 STEEL, PAY?; f/s1_1, a second run s2_1), YES: WHO WILL BUY? SELECT, ' PASS, FRIENDS.' / THEY HURRY OFF. (sy0-sy2);
NO: THUGS ACCOST YOU! and fight set 3 on the street: the arena's 1,250 cells and the fourteen places equal slot for slot
(places_street_*, arena_street_*); [4C59] 1: YOU OWE ROAD TAX. (rt_1), 2: 'OOPS! PASS, FRIENDS.' (op_1); with [4C53] 0:
KNOW YOU A MAN IN DARK ROBES, NAMED SEBAS? YES, 'WHERE BE HE?' TELL TRUTH LIE, 'THANKS. PASS, FRIENDS.' (lk_1-lk1);
LOOKING FOR SOMEONE? YES, 'WHO?' SEBAS DREAM MERCHANT OTHER: DREAM MERCHANT, HIS SIGN IS A HALF-CLOSED EYE. (lf1_1-lf1);
OTHER, ENTER A NAME., ARIELA typed letter by letter, 'SHE'S NOT HERE YET. PASS, FRIENDS.' (lo0-lo9). All equal but the
mini-map (ours by the dice, rerun until the same branch); LIE: 'LIARS!' and fight set 6 (five EVIL WARRIORs, four ROGUEs, two
BLACK MAGEs, a BLACK WIZARD): the arena and the eighteen places equal (places_liars_*, arena_liars_*). Not compared: event 36's
DARK FIGURES LURK HERE. (RANDOM 30, 1 in 31, the first time only), SEBAS' 'ISN'T EVERYONE?'.
**The bar (event 23 at 5,11, entered from 5,10 S; facing north it says nothing: [4C05] is the facing):** A NOISY BAR. (at night;
SLEEPY by day) WHAT DO YOU DO TALK DRINK LEAVE (f/br_1), TALK: PEOPLE ARE WORRIED ABOUT SOTH. (bs0), WHAT DO YOU DO (bs1),
YOU DRINK. NOW WHAT DO YOU DO (bs2), LEAVE: 'COME AGAIN SOON.' (bs3): equal but the mini-map. At night each choice that
matches RANDOM 2 brings YOU DO IT TOO LOUDLY. and fight set 7 with [7EE6] 1 (the fifth DRINK in the original, bl4): the
arena's 1,250 cells and the fifteen places equal, the foes far off at 31-36, 18-19 (places_bar_*, arena_bar_*). Signs (events
1-11 on bytes 1-11, entered from the north): A SIGN SHOWS A FLUFFY PILLOW. (0,2), A HALF-CLOSED EYE. (9,14), A LIT CANDLE.
(4,9): equal (h1_1, h6_1, h7_1).

**The temple's cure lines (Combat 229, lab combat229; the original on :90 from slot E at 2,5, the game speed DS:0x8C3D
poked to 200 so each line holds 20 s; ours on combat229/gameW2, Combat 228's gameW with SIR LOIN's shield cursed, .JNK
byte 0x36):** **CURE DISEASE does nothing and says nothing** at any speed (f/c1, a second look d0 by H): the temple's
case 1 (GAME.OVR 0x48E3) calls an empty routine (0x426B); ours had said IS NOT DISEASED (or lifted the diseases with IS
CURED): game.json heal_page empty_cures. **RAISE DEAD** on LUNA TICK poked dead (a half-elf): LUNA TICK on row 18 in her
list colour (light magenta: she can level up), IS RAISED on row 19 (f/h10, again r1). **REMOVE CURSE** on SIR LOIN with
his readied shield poked cursed (item +0x36): no question, SIR LOIN, HAS AN ITEM UN-CURSED (f/k11); the shield unreadied
(+0x34 0) and still cursed, so a second REMOVE CURSE says the same (m0); LUNA TICK with nothing cursed: IS NOT CURSED. CAST
CURE ANYWAY?, YES: nothing said (p11, p12). Ours drew every name light cyan; now the list colour (GameScreen.name_color).
**By the code only** (no save has a curse effect): the temple asks about effect 0x24 (Bestow Curse; GAME.OVR 0x4587), but
the spell (0x2CD27) takes effect 0x2B, saying IS CURED. (0x3113D, DS:0x19F3) and then IS UNCURSED (DS:0x20F4, no hyphen),
so a member cursed by the spell alone is asked nothing and stays cursed: heal_page curse_spell_drops 43, uncursed (ours had
taken 0x24 with IS UN-CURSED). After: c1 (but SIR LOIN's poked HP), k11, m0, h10, p11, p12, q0 pixel-equal to oursC3.

**The dread wolf at 11,10 (Combat 229, lab combat229; the original on :90 from slot E, entered from 10,10 facing E; ours on
combat225's gameR):** event 42 (square byte 170; ECL1.33 0x9A70, once: [4C12], and only while [4C81] is 0): PICTURE 24,
THE FELL DREAD WOLF SPEAKS! (f/z0 equal to oursY but the QoL mini-map), WAIT_KEY, then 'MINIONS! REAP MORE DEATH KNIGHTS
INTO SOTH'S SERVICE!' (gone at once at the save's game speed 0, in both) and set 9 of the fight tables (0x9AD5, [4C58] 9):
SPRITE_START 70, 1, two HELLHOUNDs, two EVIL WARRIORs and a BLACK WIZARD. **The arena** (far DS:0xBD7A, the tile + 1 in
memory) against ours' all 1,250 cells equal (arena_wolf_orig.txt, arena_wolf_ours.txt); **the places** (DS:0xB58F) all
eleven the same, slot for slot: the party at 26,12 27,13 25,11 24,12 25,13 23,11, the hounds (size 3) at 28,13 27,12, the
warriors 29,14 30,14, the wizard 27,11 (places_wolf_orig.txt, places_wolf_ours.txt); the field view the same (f/z10 against
oursY/z10 but the first to act: SIR LOIN in the original, MOONSHINE in ours, the dice). Equal, no change. Not compared: the
pages after the fight ('BRING MORE COURAGE NEXT TIME!' on a loss, 0x9B8E). Lab note: a step blocked by a wall runs the
square's own event again in the original (oent2.sh at 11,10 facing N, f/y_1), which is how the fight was first found.

**The rooms of event 33 (Combat 229, lab combat229; 8,11 from 9,11 facing W, square byte 161; ECL1.33 0x8AE6):** a
count in [4C10]; the first visit puts [4C57] (Sebas' cell, slot E 1) into [7F79] for ON_GOTO 0x8B06, so slot E gets EMPTY.
(0x9C09; f/a4); the second picks a room at random (0x8BA4), later ones A WORKROOM. With [4C57] poked 3: PRIESTS HOLD AN
EVIL RITE., DELAY, 'HEATHENS!' (both gone at once at game speed 0) and fight set 8 ([4C58] 8, 0x9AD5): four ROGUEs, a
BLACK WIZARD and three PATRIARCHs. The arena all 1,250 cells and the fourteen places equal slot for slot (the party at
28,13 27,12 29,14 30,13 29,12 31,14; the foes at 26,12 27,13 25,11 28,14 25,12 26,13 24,11 27,14: places_priests_orig.txt,
places_priests_ours.txt, arena_priests_*.txt); the first to act the dice's (BOO BEGONE, LUNA TICK in ours: f/b40 against
oursP/b40, so the views differ). Equal, no change. **With [4C57] 0:** MEN STAND AT A TABLE., ANGRY, THEY DEMAND YOU LEAVE.
DO IT? (f/c3_1, d40 equal but the mini-map); NO: fight set 4 (six ROGUEs, a BLACK MAGE and a BLACK WIZARD), the arena and
the fourteen places equal (places_men_*.txt, arena_men_*.txt). **YES differed, fixed:** 0x8BBA writes the old square into
C04B / C04C and 0x8BC8 CLEAR_TEXT_EXIT draws 9,11 W with the room's door ahead (f/c42; a second run c52 the same); ours
kept 8,11's room on screen (Pool's stale view after a script's move, main chat 110). Talonius' Pools eclmenu.pas WriteGbvm
(read only) marks the picture state dirty on a write to the party's x, y or facing, so UpdateEclDisplay draws the view at
the exit: ecl.json rule exit_redraws_moved (ecl_vm.gd pos_dirty). After: c42 equal but the mini-map (oursM3). Not
compared: the TOUGHS (2).

**Sebas' hideout, a shop's BUY and the leave question (Combat 228, lab combat228; the original on :90 from slot E with
oent2.sh's bank pokes; ours on combat225's gameR, `mem=` at the engine's address, 0x4C57 at 0x4A57):** Sebas is event 22
(square byte 150) at 12,14, entered only from the east (13,14 facing W). **0x4C57 = 3:** KILL THE FRIENDS OF SEBAS! (gone
at once: no WAIT_KEY), [4BF0] into the party's x puts it back on 13,14 (both: 13 14), LOAD_MON 33 and COMBAT: the arena in
memory (far DS:0xBD7A) against ours' all 1,250 cells equal (arena_sebas_orig.txt, arena_sebas_ours.txt). **The figures'
places (Combat 229, lab combat229):** the original's arena slots in memory (DS:0xB58F, 4 bytes a slot: x, y, slot, size;
Pools' arenaSlots), read in two runs with the same 17: the party's six at 28,13 27,12 29,14 30,13 29,12 31,14 and eleven
SIVAKs at 34,13 32,18 26,12 33,12 33,18 27,13 35,13 33,19 25,12 34,12 34,19; ours' places the same, slot for slot
(places_sebas_orig.txt, places_sebas_ours.txt: a C229POS print in a lab copy). Equal, no change. The first to act not
compared (the dice). **4 and 5:** YOU ENTER SEBAS' HIDEOUT., IT IS EMPTY..., the earring, ARIELA'S!
with PICTURE 6, 0x4C57 5; the next visit the first two pages and CLEAR_TEXT_EXIT: f/u_1-u2, v0-v5 equal to oursU but the
QoL mini-map. **The weapons shop** (15,11 from 14,11 facing E; SHOP 3): BUY's list, a SHIELD bought by SIR LOIN (1,360 to
1,348 steel, the page kept, PERSONAL FUNDS updated), POOL (the menu with TAKE and SHARE, PERSONAL 0, POOLED 7,933) and a
PLATE MAIL from the pile (7,573): f/w_1-y5 equal to oursB but the mini-map. **YOU ARE ABOUT TO LEAVE** (the step script,
0x8263: the square byte 15 facing W, slot E's own 15,3): NO writes 255 to the move lock 0x7EC9 and the party stays (f/z2;
Up asks again, z3); Combat 227's "next square's event did not run" (f/e13c3) was this lock, raised there by a stale
square byte. Ours the same (oursZ: 15,3 kept, z0-z3 equal but the lit member, moved in the original by an earlier key).

**The crypts, the tunnel west, SIR GARREN and Lord Soth (Combat 221, lab combat221; the original on :90; new original
slots D (the tunnel ECL2.49 1,0 S, after Sturm's tomb and a random fight at 1,14), G (the tunnel 8,11 W, before SIR
GARREN), H (the map of the lands at the tower after the tunnel); ours on combat221/dkgameI with the original's SAVE):**
**Compared:** the crypts from J with combat220's frames (h11-r110, 93 pages: the torn crypts, the hordes, DURFEY's
pages, OFF LIMITS, YOU DESCEND WITH OTHER KNIGHTS, ANOTHER FORCE OF KNIGHTS, Sturm's tomb at 5,13); the tomb's tunnel
west (ECL2.48 event 14 at 2,13 sets 0x4C6A bit 4 and says nothing; 1,15's door S is the way into ECL2.49 at 1,0 S);
then ECL2.49 from D (f/t40-z13: the dragon and SIR GARREN at 1,3, the hordes at 3,7, 8,5, FLARE at 12,2, the
treasure fights at 14,7 and 12,11) and from G (f/g10-p74: the corpses' fight at 7,11, SIR GARREN's menu, TAKE SWORD,
DAMAGE, DURFEY shatters the sword, JOURNAL ENTRY 31, Soth's bolt, WATCH, DURFEY hit; VIEW SIR LOIN; 6,15's pallets,
ATTACK, YES, Lord Soth's fight, his pages, YOU PROCEED INTO THE FRESH AIR, the map of the lands): **all pixel-equal
after nine fixes**, but the dice (who moves first, who DAMAGE hits, the hit points) and the mini-map's place line
(QoL: with x and y both two digits its time goes up a row, main chat 118). (1) **SPRITE_START 255 shows its picture
at any distance** (0x8CEE START 255, 2, 1, 0; 0x8DB4 255, 1, 1, 15; 0x9036; f/i14, j14, m16; Pools' DisplayMonster:
the picture when the distance is 0 or the sprite 255; ecl.json sprite_255_picture_at_once). (2) **The refresh CALL
clears the picture flags** (ECL2.49 0x820B PICTURE 5, CALL 0x2DCB, SPRITE_START 64, 2, 255: SIR GARREN's figure,
f/u14; refresh_clears_picture as Silver's). (3) **A joined NPC fights as its CPIC block** (DURFEY, NPC_ADD 74: .GAM
0x3E 0xB2, 0x61 74; f/u31; npc_cpic_icon as Curse's). (4) **The fight panel's name light magenta when the member can
level up** (f/u31, w21, x21; Pools' DisplayCreatureName). (5) **DAMAGE ends on PRESS BUTTON OR ENTER TO CONTINUE**
(f/g22, g32; damage_press_own; START.EXE holds both prompts) **and each hit redraws the list on the current member**
(f/g32: LOAD_CHAR DURFEY, DURFEY lit; damage_lights_current). (6) **Every game: a figure a script starts after its
fight stays** (0x896E COMBAT, SPRITE_START 64, 0, 255: SIR GARREN's figure under his menu, f/g17; main.gd
_on_treasure_closed took it down with the fight's old picture). (7) **CLEAR_TEXT_EXIT's redraw prints the place line**
DAMAGE had blanked (f/g34). (8) **VIEW's boxed page** as Champions' (f/g51: the .GAM's race, class, order, god, robe at
0x20-0x24; the name in the level-up colour; no VIEW: title, ITEMS lit as Pools' ViewCharMenu; the rule over the middle
pillar is 8X8D1 202's symbol 12, a cross: frame fixed cross). (9) **Esc on the map of the lands clears the text box**
(f/p50, p60; Pools' MapMainMenu ends its loop, whose end clears the box). **Seen, not built (small):** after the
exit the original's list stays as DAMAGE drew it (DURFEY lit, f/g34, and after a turn g41) though the member is SIR
LOIN again (VIEW, f/g51: Pools' EXIT restores the LOAD_CHAR'd member); ours lights SIR LOIN at once. After the tunnel's
NEW_ECL 17 the map's party mark stands a row up (y 75) until Esc's redraw puts it at the tower (y 83, f/p50, p60);
ours keeps y 75. The random undead fight's first page (0x8B7B START [7F7A], 2, ...) not met in ours (quieted).
**Next on the path:** the dragon pit's cave (ECL2.50) from 12,4 on: the rope bridge, SPARK, SIR KARL, the death dragon
(Combat 231 compared its first pages); the kuo-toan ship (ECL2.65); a .PTY writer; LOAD_WALLS' slots 1-3. (Combat 232: the cave and the ship compared, below; the .PTY writer
built by Combat 223; LOAD_WALLS' slots 1-3 have nothing to build, Combat 223, above.)

**The map of the lands after the tunnel (Combat 222, lab combat222; the original on :90):** from H, MOVE and four
Rights and three Ups: pixel-equal step by step (f/b0-c1) until ours met a random A DRAGON PATROL SWOOPS DOWN (c2: the
dice). **Esc in the map's move mode takes a step at the heading** (f/e0, e1: heading 0 at 6,6, Esc, MOVE ENCAMP at
6,5; the second look, combat221 f/p50, p60: after the tunnel the mark a row down, 2,8 to 2,9, and the clock 12 hours on,
slot H's 01:26). Talonius' Pools explore.pas MapMainMenu ends its loop on any extended key in move mode, Esc too, and
ResolveMovement then takes MovePartyWilderness's step; E leaves with none. **The heading is the party's facing**
(Pools' one mapState.facing; the original's [4BEA] 4 after the tunnel's 6,15 S): ours kept the last map step's (0) and
the Esc step went north, refused. Built: overland_walk escape_steps, heading_is_facing (main.gd _move_menu_key,
_sync_position_to_vm, _kov_step: a map arrow turns the party too); ours' p60 now pixel-equal. So the "mark a row up"
of Combat 221 was this step, not a stale mark.

**The map of the lands' encounters and places (Combat 231, lab combat231; the original on :90 from slot H, ours on
combat221's dkgameI, whose H is the original's):** the dice reached by pinning: in the original the loaded ECL1.17 sits at
linear 0x49F00 (bank 0x7C00 at 0x49900), and opin.py turns a RANDOM into a WRITE_MEM of the wanted value; ours takes the
same pins (srcR, HEAD + lab keys rnd= and code=). The encounter roll (0x8B20) comes when the step count [4C39] is 4 or more
and the die is under 20; 0x8B4C's 5 is the undead and 6 the friendly branch, which by day goes to the undead unless the
party are heroes ([4CD0]; patched 0x8FBC to reach it); the region tables are picked by [4C38] from 0 (both games). The
night is an hour over 14 ([4BC9]). **Compared, pixel-equal:** THERE IS A PARTY OF HUMANS IN THE DISTANCE., MONSTERS,
DRAGONS (at night), ATTACK FLEE TALK WAIT; FLEE's YOU ESCAPE! and YOU TRY TO FLEE, BUT YOU CANNOT ESCAPE THEM. (escape when
the roll is at least 20 x the difficulty); TALK's YOU TALK TO THEM. / THEY PASS BY AND LEAVE YOU ALONE., the 1000 XP and
ONE RELATES A STORY, 'SOME CRAZY DWARF ... (f/e0-e5); THEY DON'T UNDERSTAND YOU. (monsters); WAIT's YOU WAIT AND WATCH.;
YOU STUMBLE INTO A GROUP OF MONSTERS.; the friendly five: A WANDERING CARAVAN OF PEOPLE PASS BY., the merchant caravan
(DO YOU ACCEPT? NO; YES: THEY SET UP A TEMPORARY STOCKADE., the shop BUY VIEW POOL APPRAISE EXIT, THE MERCHANTS
DISMANTLE THE WALLS.), the aged adventurers' training (the hall, BEGIN ADVENTURING, THEY COLLECT THEIR THINGS AND MOVE
ON.), the pilgrims (the temple HEAL VIEW POOL APPRAISE EXIT, THEY BLESS YOU AND MOVE ON.), the camp (THE PARTY MAKES CAMP,
REST); THE MOUNTAINS ARE TOO HIGH!!!, YOU DON'T HAVE A BOAT!!!, A DRAGON PATROL SWOOPS DOWN AND ATTACKS. (x 9 or less, y 6
or less, [4C7C] not 255) and its leadership page; thirteen places' pages with DO YOU ENTER? NO (the cave, Dargaard Keep,
Quazle, the Cerberus graveyard, Cerberus, the strange town, Throtl Keep, Cekos, Turef, the beached ship's two pages, the
farming village, the strange house, the faeries' two pages and their YES NO); the kuo-toans' two pages and the ship's first
(ECL2.65, YOU ARE LED TO A TINY CELL). Ours differs only by its QoL mini-map, and where the party was poked onto a square the
original keeps the old mark drawn (my pokes). **Two differences, fixed:** (1) **TALK always became a fight in ours:** ECL1.17
0x8E44 PARTY_CHECK [7C19] (Charisma) writes the least, the most, the mean and a found flag, Silver Blades' routine (its
outputs moved to 0x7F83-6 in memory: 15, 18, 17, 0 for DURFEY's 15 and six 18s; unmoved, [7F82] 54 = 3 x 18, a second run),
and the talk succeeds when RANDOM 99 is over 105 - 3 x the most; ours ran Pool's two-key PARTY_CHECK, wrote nothing and
attacked. GAME.OVR 0x72E2, DKK's window read: 0x14-0x1A are the current abilities at record 0x11 + 2 x (off - 0x14), so 0x19
is record 0x1B; 0x72 the race (record 0x20; ECL2.66, 3.99: code only). ecl.json party_check_silver, window_game. (2) **The
shop's and temple's EXIT drew the last 3D square** where the original keeps the script's picture (PIC 83, PIC 85) under
THE MERCHANTS DISMANTLE THE WALLS. / THEY BLESS YOU AND MOVE ON. until PICTURE 112 (f/p32, r42; Talonius' Pools
ShopMainMenu and EclCombat, read only: no redraw out of a dungeon): game.json closing_keeps_picture_off_3d. **Not compared:**
the fights' openings (the field's scenery and the first member by the dice, as before), MONSTERS DISTURB YOUR REST and the
other rest pages (a flash before the fight), YOU HIDE UNDER SOME ROCKS (a fled patrol fight), DAVE'S CHALLENGE (no square).

**The dragon pit's cave (ECL2.50; Combat 231, lab combat231; entered from H at the map's 5,2, [4C7C] poked to 1, the
flag Sebas sets):** YOU HAVE ENTERED A MUSTY CAVE. at 15,8 W; a walk of 12 steps through a door to 13,2; YOU LOCATE THE
DOOR IN THE WEST WALL DESCRIBED BY SEBAS. and Maya's 'I THINK I NOTED ANOTHER WAY INSIDE...' (PIC 96); 10,2's THE DOOR
OPENS UP INTO THE CRUMBLING REMAINS...; 11,0's WIGHTS ARE STALKING ... and the fight (won: the original by Alt-X, ours by
autowin), THE PARTY HAS WON. EACH CHARACTER RECEIVES 737, then 'THIS WAS SIR BREGEN ...' (PIC 74); 10,4's vestments, 8,3's
skeletons, 9,5's THE DREAD WOLF WALKS OUT OF THIN AIR. and AS THE WOLF DISAPPEARS ..., its fight and won page; the walking menu's arrows (Up and Down pick the member, as ours); 12,4's YOU HAVE REACHED THE
EDGE OF A STEEP PRECIPICE. THE TUNNEL CONTINUES ..., IT APPEARS THAT MAYA FLEW OVER THE CHASM., YOU CAN FIND NO WAY ACROSS.
(the huge shapes' 15% fight pinned off at 0x822D): all equal but ours' mini-map. Not compared: the clock after a fight (the original's Alt-X came a round in: 14:01 against ours' 13:59).
Left in the cave: the rope bridge (12,6) and its crossing, the altar's treasure (9,7), the huge shapes (random 15%),
SPARK the red dragon (1,4, 2,6), the courtyard, SIR KARL, Maya's fall and the death dragon, the lair.

**The dragon pit's cave from 12,4 on (Combat 232, lab combat232; the original on :90 from Combat 231's state, ours on
combat221's dkgameI by the same walk from H, oursS4; the huge shapes' fight pinned off; flags poked alike in both for each
branch):** ECL2.50's square events (block 50 is in GEO2): 1,4 the corridor of mounds (11), 2,9 / 2,10 SPARK (12), 2,6 the
temple's huge shapes (10), 15,14 the cave mouth (16), 14,11 the nightmares (17), 15,12 the barracks (18), 4,12 SIR KARL
(24), 3,10 SIR KARL at the corner and the dread wolf (25), 6,8 the courtyard (26, open sky), 11,8 the lair (27), 12,6 the
rope bridge (30), 9,7 the altar (9); the squares of 64+ swap the wall set as the party walks through them (the on-move
handler 0x80E3: E LOAD_WALLS 3, the cave's rock; W 7, the temple's stone; DS:0xC078 3 / 7). **Compared, equal:** THE
CLOYING SCENT ...; SPARK's page (PIC 5), 'FREE ME ...' FREE INTERROGATE LEAVE, INTERROGATE's 'I KNOW THAT SIR KARL IS JUST
EAST ...' and FREE DRAGON LEAVE, FREE ('THANK YOU MORTALS! I KNOW ...', 'I SHALL BE ON MY WAY OUT.'), LEAVE with the dread
wolf alive (URKK!, the wolf's page PIC 24, the event ends) and with it dead ([4C81] 1: the skeletons' fight, 2857 XP);
ENTERING DISTURBS THE HUGE SHAPES ... and its fight (1314); THE DRAGON YOU RELEASED LIES IN A SMOKING PILE., THE CAVE ENDS IN
AN OPEN MOUTH ... CLIMB DOWN? NO and YES (ENERGY ERUPTS ..., DAMAGE 4d6: one roll for every member, three pages); the
walking menu's Right moving the light (five to ENCAMP) and the camp; the nightmares (2701) and the barracks (2746);
YOU COME UPON SIR KARL ... HE LEAVES THROUGH THE NORTH DOOR. (PIC 77); SIR KARL PAUSES AT THE CORNER ..., THE EVIL BEAST
FORMS ... (the wolf's picture after the refresh CALL), the fight (3665) and THE DREAD WOLF LIES AT YOUR FEET ...; the
courtyard, Maya (PIC 96), SIR KARL (PIC 77), the lance (PIC 114), the death dragon's page and fight (1285), SILENCE
DESCENDS ... (PIC 76), the lance's treasure page (285 XP each: Krynn's treasure experience), FOOTMAN'S DRAGONLANCE taken; the
lair (TREASURE LIES SCATTERED ABOUT., 38314 XP each, PLATE MAIL, LEATHER ARMOR, SHORT BOW), THERE IS STILL TREASURE LEFT ...
NO; the rope bridge (YOU FIND A COILED ROPE BRIDGE ... DO YOU CROSS? NO: the text and move mode stay; DO YOU WISH TO CROSS
THE CHASM? YES: 12,4 N, the event at 12,4 not run; the precipice's LUCKILY, THE ROPE BRIDGE IS STILL HERE. YES: 12,6 S); the
altar (2092 XP, CLER SCROLL 3 SPELL, WHITE MU SCROLL, SHIELD, PLATE MAIL). Ours differs only by its mini-map, the clock, the
dice's HP and its QoL place line, wrapped beside the mini-map at 15,14. **Five differences, fixed:** (1) **SPARK's LEAVE
with the wolf dead drew the skeleton over SPARK:** 0x8B07 PICTURE 5, then 0x8DC0 SPRITE_START 255, 0, 1, 0 with no refresh
between: the original keeps SPARK (f/h8); the barracks' same START after a step draws the skeleton (f/r3). Pools' ShowPicture
sets the monster's picture flag and DisplayMonster draws nothing while it is set (Talonius' Pools eclvm.pas, eclmenu.pas,
read only): ecl.json picture_blocks_monster. (2) **The place line a DAMAGE blanked came back at move mode's EXIT:** after the
cave mouth's hits, Enter on move mode's EXIT and the walking menu's Left / Right leave it blank in the original (f/n3, o1),
Up (the member above) draws it (o2) (Pools explore.pas MapMainMenu, read only: no PrintMiscInfo for those); ours drew it
(main.gd, the move-mode games: Silver Blades and Champions too, from the code). (3) **ESC in the camp menu** is EXIT in both
(ours' lab key was wrong; no change). (4) **The loot menu's light:** the original lights again the place of the word last
chosen from it: VIEW after the sheet (f/z0), TAKE after TAKE: MONEY ITEMS EXIT (zg1, zo1), POOL at TAKE's place once the
last item went (zb0) (Pools postcbt.pas LootMenu's savedMenuClear, read only); ours lit EXIT, POOL, VIEW: game.json loot
menu_keeps_choice (treasure_screen.gd, the vault's rule). (5) **GIVE_EXP's message is cut to 40 characters:** 0x967C
GIVE_EXP 1, 50000 prints CONGRATULATIONS THE PARTY GAINS / EXPERIEN (f/zc0, zc1, zd0); ours EXPERIENCE!: ecl.json
give_exp_text_40 (the one-member message cut the same way: code only). Ours after the fixes (oursS4, oursT2): equal.
**Not compared:** the huge shapes' random fight (pinned off), the rest-interrupted patrol, the fights' openings (dice),
YOUR ESCAPE IS CUT OFF. (fleeing the wolf), the death dragon's flight branch (YOU SUCCEED IN FLEEING ...), the
DO YOU CONTINUE? leaving page from inside.

**The kuo-toan ship (Combat 232, lab combat232; the original from slot H on the map's 5,8 with [4C3C] 4, frames f/S0-ZN5;
ours oursShip by the same keys, its three fights won by autowin, the ambience line at 2,6 pinned alike):** ECL2.65: the
cell, the cell block, the slaves' plan (JOURNAL ENTRY 15), the galley, the pantry, the dining room (IGNORE HIM, then FIGHT:
a slave tugs, IGNORE THE KUO-TOA: bored), the hall at 6,7, the temple with YES and its fight (2772 each; the torches set
the ship ablaze), the slaves' BURN THE BOAT at 11,11, the deck at 10,9, the rummaging fight at 10,3 (SEARCH YES), the
captain's chamber at 12,4, the closet at 14,5 (DAMAGE 2d5+3 on all seven, the page breaking mid-line with DAMAGE. carried
over; 942 XP and a MACE taken, TAKE lit after), the kuo-toa at 11,6 (RETREAT to 9,6, then ATTACK, 3482 each, THE WAY IS NOW
CLEAR), the bow at 15,6 (GIVE_EXP 60000's line overwritten at once by YOU LEAP...), and ECL1.17's AS THE SHIP BURNS... and
CONGRATULATIONS ... EXPERIEN (a second look at Combat 232's 40-character cut). All equal (cmpq.py; fights aligned by
page: the won pages f/ZA2, ZD2 and ZK3 pixel-equal) but the clock, the closet's roll (the original 6, ours 9) and the HP
that follow from it. **One difference:** (6) **a script menu opens on its first word:** after IGNORE HIM FIGHT's FIGHT was
taken by its letter, the original's FIGHT ANYWAY IGNORE THE KUO-TOA came up with FIGHT ANYWAY lit (f/X18); ours kept the
letter's place, IGNORE THE KUO-TOA (second look: Talonius' Pools eclvm.pas EclHMenu sets the light to the first word, read
only): game.json menus script_menu_first, Champions' rule (ecl_vm.gd). Ours after the fix: oursX, f/X16-X18 equal.
**Not compared:** the ship's other answers (FIGHT ANYWAY, the cell guard's branches, NO at the temple and the closet).

**Cerberus at peace (Combat 233, lab combat233; the original on :90 from slot H with [4C7C] 255, the cave's end, and the
map's 24,4; ours on combat221's dkgameI by the same keys):** the game's order: the cave's end (ECL2.50 0x9676) sets [4C7C]
255; Gargath's tavern man then says SEE ZAKARIE ... IN NORTHEAST CERBERUS (ECL1.36 0x9265); ECL1.17 0x8475 enters Cerberus
by ECL3.80 when [4C7C] is 255 (ECL3.84, the plain town, before); the graveyard (ECL2.64) sets [4CA5] 1, the undead's
town, after. ECL3.80 at [4CA5] 0, walked (f/b0-o5, p0-w11, x0-I2, RA-RH, FC, GB): the main street, the main section, the
tavern's sign and its MAYOR MURDERED (an EXIT menu after), Left / Right in the walking menu, the inn's sign and innkeeper,
the town hall (THE TOWN HALL LOOKS DARK. ENTER? NO, then YES: EMPTY AND SILENT), the PRIVATE sign, the mayor's quarters
(the text kept across turns), Zakarie at 1,0 (MAYOR, YES to DARGAARD KEEP, FREE THE SERVANTS, NO MORE I CAN TELL YOU,
FAREWELL), the stocks, the armory's barricade at 13,0 E, the shop's sign, LEAVE CERBERUS? NO, the shopkeeper without and
(poked [4C4F] 1) with the rug (six rows, row 22; SELL YES: the treasure page, SHARE, EXIT), the bazaar, a booth, the tent
(WILL YOU ENTER? YES) and the fortune teller's YES, NO and ATTACK, the garden, rutabaga, asparagus, broccoli, a house and
its neighbour (once), rest in the street (YOU'RE POLITELY ASKED ONLY TO SLEEP IN THE INN., camp left) and in the inn (an
hour), LEAVE CERBERUS? YES and the map's obelisk (FOR MAYA AND SIR KARL GAARDSEN, the symbol of Paladine). All equal
(pcmp.py) but ours' mini-map and six differences, all fixed: (1) **a closing quote alone on the next row:** Zakarie's
"...ALL OF KRYNN.' " broke before the "'" (f/o0): the string's trailing space is its last character, so "' " is a chunk
of its own that doesn't fit; ours cut the text's trailing spaces first (main.gd _wrap_body; game.json
text_keeps_trailing_space; Talonius' Pools DisplayMessageWindow, read only). (2) **a treasure find's money is worth no
experience** and (3) **a find worth none has no experience lines:** the rug's 1000 steel (TREASURE, no fight): THE PARTY
HAS FOUND TREASURE on rows 3 and 10 only, every member's experience the same after (two runs, f/v0 = f/S0; f/K11, J0;
f/V10-V60 against f/Y*); ours gave 285 each and drew the lines (game.json money_xp, loot xp_hidden_at_zero; Pools counts
money, postcbt.pas, read only; the commander's gift's 80 was its +1 item's). (4) **SHARE gives nothing to a member over
the load ceiling:** steel +425 +167 0 +120 +167 +121 0 in both, but BAND AIDA (2606 carried) kept her 3 jewelry (f/V20);
ours' Pool SHARE, with the original's bugs on, wrapped her room to 64783 jewelry (game.json share_clamps; Pools money.pas
CheckOverload, read only). (5) **the map of the lands' menu ignores Up and Down:** MOVE ENCAMP, Down Down, ENCAMP VIEW:
SIR LOIN (f/W3; camp keeps its own member, f/Z61); ours moved it (overland_walk menu_keeps_member; Pools explore.pas
MapMainMenu, read only). (6) **block 80's 3D view doesn't wrap:** at 11,2 E and 13,1 W the original draws nothing past
the north edge, ours a far wall's 8x8 piece from the other edge (f/q17, r2; game.json view_unwrapped_blocks [0, 80];
Pools and Silver view3d.pas GetWallType, read only). **Not compared:** the town's random fights (none at [4CA5] 0), Dave
in the stocks (heroes only), the clock after the inn's rest beyond the frames.

**The Cerberus graveyard's funeral (Combat 233, lab combat233; the original from slot H with [4C7C] 255 on the map's 21,4;
ours by the same keys, the fight won by autowin, the original by Alt-X and CONTINUE BATTLE? NO):** ECL2.64: TWISTING PATHS
..., the gate man's directions, A DOG SITS OVER A GRAVE TO THE NORTHEAST. (Up / Down on that PRESS step the lit member,
as press_steps_member), the walk north past THE WARD ON THIS FENCE RADIATES EVIL. (8,13), 5,8 N's THE FUNERAL IS INSIDE.
WILL YOU ENTER? YES, the mayor's funeral (NOTHING ATTACK CORPSE TELL PEOPLE: TELL PEOPLE, then the box's ATTACK CORPSE
NOTHING with WHAT DO YOU DO: NOTHING), LAUGHTER FROM OUTSIDE, THE MAYOR'S BODY ANIMATES ..., the leadership page, the
won page (340 each, FOUND NO TREASURE: pixel-equal), the corpses' and the smoke's pages ([4CA5] 1: Cerberus' undead
town next). All equal (f/ga0-gi2) but ours' mini-map and the clock after the fight (a minute: Alt-X came a round in), and
**one difference, fixed:** (7) **tile 0 of a wall's pieces is never drawn:** ours drew wall set 4's tile 0 (a "C" on black,
8X8D2 block 4) in walls 8 and 9's pieces, a grid of C's over the graveyard's sky (f/gc6 against ours); the original
leaves the backdrop (Talonius' Pools view3d.pas DrawWallSlice, read only: a slice of 0 is skipped). dungeon_view.gd
_blit_part; Pool's tile lists have a clear tile 0 already, so only Death Knights' own tiles change. **Next in the
graveyard:** the rest of ECL2.64 after the funeral (the dog, the coffins, the gravedigger, the runes and the four wards,
the diary, the captive, the woman, the undead gate guards, the tunnel to Dargaard Keep), then Cerberus at [4CA5] 1.

**The Cerberus graveyard after the funeral (Combat 234, lab combat234; the original on :90 on from Combat 233's funeral,
the script's wandering-monster RANDOM 0x854A pinned to 99; ours by the same keys with rnd=854A:99, fights won by autowin,
the original's by Alt-X, NO):** ECL2.64 from 5,7 to the way out: the gravedigger at 1,1 W (LEAVE, THE GRAVEDIGGER BLOCKS
YOUR EXIT, GRAB RUBY, journal 51, the shovel), the runes at 2,1 (A PATCH OF FRESH EARTH before the shovel; the dig, [4C89]
1), the dog at 10,13 (IGNORE IT, then CALL IT), the woman at 9,9 (YES by Enter, YOU USE THE SHOVEL, GIVE_EXP 10,000:
CONGRATULATIONS THE PARTY GAINS EXPERIEN, the 40-character cut as give_exp_text_40), the ward at 8,13 (the dog's text,
NO, then YES; RADIATES GOODNESS after), **the undead gate guards** (0x83C7: the vector at 0x8000 runs before a step, with
the square and facing the party leaves: at 8,14 facing S and stepping, as the funeral's 5,8 N; NO writes 255 to 7EC9
and the step is dropped; YES, the fight, 501 XP each, and the step then completes to 8,15), the captive's wraiths at
12,10 (662 each, 10,000), the walking menu's AREA by Return after arrows (the area map stays in the view into move mode
and while walking: equal), the chapel at 2,14 W, the diary at 0,15 W (journal 38), the ward at 0,7, the gravedigger's
hovel again, the cleric's body at 0,2, the ward at 8,0 ("EVIL WARD" in its line), the coffins at 11,0 (NO, then ONLY
DUST) and 13,0 (the spiders), Ariela's coffin at 15,0 (LOCKED SHUT, no key), the last ward at 15,7 (THE GREAT SIGH,
25,000), the funeral hall again (ALL IS QUIET), the exit at 8,15 S (NO, then YES: THE DOG RUNS BACK, NEW_ECL 17 and the
overland's obelisk pages, YOU ARE AT THE CERBERUS GRAVEYARD). **No difference:** 303 frames compared (all from the ward at 0,7 on, a sample before), equal outside ours' mini-map
and the place line (the logged wrap of a long line, known-differences; the clock one minute behind per Alt-X fight, 1 to
3: the lab's autowin plays no round). Not reached: the tunnel (Ariela's key, [4C4A]), the dog's dig (needs [4C87] 1:
the shovel comes first on this route), the whining at the woman's graves (the same), the mausoleums at 11,1 and 10,2
(before the funeral only), the wandering undead (pinned off). **Next:** Cerberus at [4CA5] 1 (ECL3.80).

**Cerberus under attack, [4CA5] 1 (Combat 234, lab combat234; the original on :90 from slot H with pokes overland 24,4,
[4C7C] 255, [4CA5] 1; the town's wandering-monster RANDOM 0x83C5 pinned to 99; ours by the same keys, rnd=83C5:99):**
ECL3.80's arrival (0x805A, outside the traced code: GOSUB 0x8230, the party to 7,15 N, CALL 0x2DCB) THE MAIN STREET ...
SCREAMS AND FIGHTING FROM THE NORTH, UNDEAD CREATURES CHARGE FORWARD! (4 spectres, 4 wraiths: 1567 each; its YOU STILL
HEAR FIGHTING line after the fight shows in neither), UNDEAD MARAUDERS FILL CERBERUS at 7,8, the giant zombies at the
town hall (7,5 N stepping: the line, then the fight at once, 685 each; NOW THAT THE ZOMBIES ARE DEFEATED, YES), the
townsfolk (journal 48), Zakarie's house at 1,0 W (SIGNS OF A STRUGGLE), the inn at 10,5 (THE WALLS ... BLOODSTAINED,
the spectres, 2000 each), the signs and the bazaar on the way, the fortune teller's tent from 15,14 S (NO, then YES:
the fortune teller and four of his men, 6394 each and their items; Zakarie's lines; GIVE_EXP's line cleared at once
by the CLEAR_TEXT_EXIT after it), the town hall again (YOU BRING ZAKARIE ..., the armory's word), the armory from 13,0 E
(THE MAGICAL BARRICADE HAS BEEN LOWERED, the treasure: 1000 steel and GAUNTLETS, RING, CHAIN MAIL, MACE), the tavern
(A SHAMBLES), LEAVE CERBERUS at 15,8 E (NO, then YES: [4CA5] 2, the obelisk's pages). **Three differences, fixed:**
(8) **the loot menu's keys** (f/cp2-cp3: Enter on the lit VIEW opened SIR LOIN's sheet, ours did nothing and went out
of step; f/cr0-cr1, de1-de4: Right moved the light; f/dd0: End changed nothing): game.json loot plain_menu (Silver's
keys) and the new plain_extended_keeps (Home / End and the other extended keys keep the member; Pools postcbt.pas
LootMenu, menucore.pas MenuHorizontal, read only); (9) **a find's experience and the no-XP cell** (f/cz2: the armory's
800 each, ours 514): the pile's money counts (1000 steel are 2000, as Champions'), and the rug's sale gave none
because its script sets [4CF5] 1 first: Silver's no-XP cell (game.json no_xp_cell: nobody gains, no experience lines,
cleared after; Talonius' Silver Blades postcbt.pas, read only; main.gd); Combat 233's money_xp false and
xp_hidden_at_zero were that cell misread and are gone; (10) **back from the item list** (f/dc1: an item taken, Esc lit
MONEY on TAKE: MONEY ITEMS EXIT, ours ITEMS): loot list_exit_keeps_light (Pools LootTakeMenu's one light). Equal
besides (after the fixes): the treasure's item list re-ordered after a take (f/cs0), the fights' won pages, the walks
(the 3D view's sky at 14:00 by each side's own clock; the clock one minute behind per Alt-X fight; the poke mark on
the overland, Combat 233's). Not reached: the stocks (Dave), the shop (no rug), the fortune teller before the town hall
(THE FORTUNE TELLER LOOKS SURPRISED), the wandering undead (pinned). **Next:** Cerberus at [4CA5] 2 (restored).

**Cerberus restored, [4CA5] 2 (Combat 234, lab combat234; slot H with pokes overland 24,4, [4C7C] 255, [4CA5] 2,
[4CA7] 3, [4CA9] 1, [4CAA] 2, the cells the original held after the run above; ours by the same keys):** the arrival
(CERBERUS IS BEING RESTORED ...), YOU'RE GIVEN A HERO'S WELCOME at 7,8, THE TOWN HALL LOOKS DARK. ENTER? at 7,5 N (NO,
then YES: TOWNSPEOPLE CHEER AS YOU ENTER.), ZAKARIE IS ASLEEP at 1,0 W, the inn's new keeper, the signs, the tavern's
cheers, the bazaar and the garden being restored, the rutabaga, the tent (YOU FACE AN ORNATE FORTUNE TELLER'S TENT,
YES: nothing inside), LEAVE CERBERUS and the obelisk. **No difference:** 146 frames equal outside ours' mini-map (eb0:
the poke mark). **Next:** the next place on the map of the lands in the game's order (Zakarie's word: Dargaard Keep;
from the graveyard's tunnel with Ariela's key, [4C4A], or the map's 22,3).

**Dargaard Keep's gate (Combat 234, lab combat234 f/fb0-fi0; the original on :90 from slot H, the map's 22,3 by pokes
[4BC3] 23, [4BC4] 3; ours by the same keys, oursQ2):** YOU ARE AT THE ENTRANCE TO DARGAARD KEEP. DO YOU ENTER? YES:
without the password ([4C4A] 0) LEAVE NOTHING; NOTHING brings ARROWS RAIN DOWN ON YOU FROM ABOVE! (ECL3.96 DAMAGE 210,
5, 3, 3, 2: one 5d3+3 roll for the party, the save bonus 2, **0x10: a member who saves takes half, rounded down**),
SIR LOIN and AXEL 17, the other five 8 (f/fd2, fe0, a second look fe1); the question again, LEAVE back to the map.
With [4C4A] 1: SPEAK, the word typed on row 24 after one blank (DENISSA), the drawbridge, the party in the keep at 8,15
N 13:26 (fi0). **Difference (11), fixed:** ours read 0xD2's low five bits as Pool's save bonus (18), so everyone saved
and nobody was hurt (oursQ fd2). Pools' EclDamage (Talonius' eclvm.pas, read only) takes bits 0-3 and halves on a save
with 0x10, Curse's 0x10 hurts in full: ecl.json damage_half_on_save (ecl_vm.gd _damage, every 0x80 form). After the
fix ours' 23 frames equal the original's but the HP digits (the dice: 12 full, 6 halved) and the mini-map. **Next:**
inside Dargaard Keep from 8,15 N.

**Dargaard Keep's first rooms (Combat 234, lab combat234 f/ga0-gj5; ours oursR, oursS, oursT by the same keys):** 8,14
THE DRAWBRIDGE CONTROLS ARE HERE ... ENTER AND LEAVE THE KEEP FREELY (arrows on its PRESS BUTTON do nothing); 8,13
'INTRUDERS!' GUARDS RUSH AT YOU FROM BOTH SIDES., the fight (won by Alt-X in the original, autowin in ours: EACH
CHARACTER RECEIVES 1750, NO TREASURE), A WOMAN APPROACHES FROM THE SHADOWS (the picture), JOURNAL ENTRY 57, WILL YOU
ALLOW LENORE TO REMAIN WITH THE PARTY? YES (she stays off the list); 8,10 THIS DOOR IS WELDED SHUT. (stepping in from
the south only; 7,10 from the east fires nothing); 4,11 LENORE STOPS YOU ABRUPTLY ... THE KEEP IS FULL OF TRAPS.;
4,13 the maid, TALK TO MAID: a key, 'OUR QUARTERS ARE ON THE WESTERN SIDE.'; 2,14 THIS GUARD ROOM OVERLOOKS THE
DRAWBRIDGE. **No difference** but one: every frame equal outside ours' mini-map (the clock a minute behind after the
Alt-X fight, as before) **except the lit member: difference (12), fixed.** After the guards' fight MOONSHINE is lit and
current (VIEW, f/go4), and no key moves the light: Up twice on the maid's menu (gi3, gi4; ECL3.96 0x8D0C
MENU_HORIZONTAL), Up, Down, End, Home on the welded door's PRESS BUTTON (gn0-gn6; the second look), End / Home on the
walking menu (go2, go3, go6, go7: Combat 233's menu_keeps_member); six Ups on the drawbridge's PRESS before the fight
kept SIR LOIN (ga0-ga5). The cause is Combat 219's step cell: [4CF7] reads 0 in the keep (peek, the original and ours'
0x4AF7 alike: the map's script clears it before NEW_ECL), and off it Pools' MenuHorizontalCharacterSelect (Talonius'
eclmenu.pas, read only) leaves the extended key unanswered, so the menu waits. Ours fell through to Pool's rule (any
other extended key lights the first member) and lit SIR LOIN. Fixed (main.gd: with press_steps_cell set, a script
menu's or prompt's extended keys do nothing unless the press_steps_member branch steps; a YES NO too, as Combat 213's
o_u1-o_u3). A dead end on the way: DS:0xC061 (Pools' inDungeon by its layout) poked to 1 changed nothing (gn1, gn2;
put back to 2).
Ours after the fix (oursV): gi0-gn6 and go0-go1 equal but the mini-map. **Still open (13), the current member after
LENORE joins:** the original's VIEW shows MOONSHINE (go4) and End on the walking menu redraws her lit (go2, go3, go6,
go7); ours keeps SIR LOIN as the walking member (VIEW and End: oursV go2-go7), though it draws MOONSHINE lit at the
list's next redraw like the original (gi0, M after LENORE's trap page). The join runs GOSUB 0x8484 (ECL3.96: LOAD_CHAR
[7F79] from 0 up, looking for DURFEY's name, [4C03] 1 or 2 by his record; a plain EXIT at 0x8C89), and the original
keeps the member that loop left; Pools resets the current member to the first only after a fight (postcbt.pas, read
only). Why MOONSHINE (index 4, not DURFEY's 6) and why the exit doesn't put the walking member back here (Combat 223's
EXIT did) are to find.

**The current member in the keep, settled (Combat 235, lab combat235; the original's frames combat234 f/gh2-go7, ours
oursV3 by keysV plus rnd=854A:99):** (13) was misread: the join leaves the member alone (in Pools' rebuild LOAD_CHAR's
member goes back at EXIT, as Combat 223's). **MOONSHINE came from three Ups on the walking menu at 4,11** after LENORE's
trap page: the lit member stepped 0 -> 6 -> 5 -> 4 (f/gh2, gh3, gh4; litrow), and ours did the same (oursS gh2-gh4).
**Difference (13), fixed:** End and Home on the walking menu do nothing in the original (End twice f/go2, go3; End f/go6;
Home f/go7: MOONSHINE kept, her VIEW f/go4); ours lit the first member (Pool's rule), so its VIEW was SIR LOIN's. Pools'
MapMainMenu passes an extended key to SelectPrevNextChar, which answers only Up and Down (Talonius' explore.pas,
viewchar.pas, read only): game.json menus `walk_extended_keeps` (main.gd _move_menu_key: Home, End and the other
first-member keys do nothing). **Difference (14), fixed, found with it:** back from MOONSHINE's VIEW by E the original
lights VIEW (f/go5); ours lit ENCAMP, the place of her page's EXIT (a mage's page has SPELLS, so EXIT is the fifth word;
SIR LOIN's EXIT is the fourth, VIEW's place, which hid it in Combat 234's run). Pools' walking loop keeps its own choice
(MapMainMenu's savedSel): Combat 212's `walk_light_kept` now covers VIEW (main.gd, KEY_V and _on_walk_view_closed). After
both: all 51 frames gi0-go7 equal the original's outside ours' mini-map but go4's HP digits (the dice). A first run went
off at gl7 on the patrol's RANDOM (ECL3.96 0x854A, 99: under 8 brings YOU HEAR A PATROL APPROACHING!, the dice); pinned.

**The rest of Dargaard Keep's ground floor (Combat 235, lab combat235 f/ha0-jo2; ours oursH, oursH2, oursJ, oursK by
the same keys, keysH*.txt / keysJ.txt / keysK.txt):** from 8,10 N: the walking menu's Right moving its light and Up
stepping the member (hb); move mode west and north to the servants' door at 1,9, YOU UNLOCK THIS DOOR WITH THE KEY THE
MAID GAVE YOU. (the arrows on its PRESS BUTTON do nothing); a patrol at 2,8 (ECL3.96 0x854A: from the ninth step, d99
under 8), HIDE ATTACK (Left / Right move its light, Up keeps the member), ATTACK: A VAMPIRE PATROL ATTACKS!, the
leadership page, won by Alt-X (1856 XP each, no treasure); the servants' quarters at 1,4 (JOURNAL ENTRY 22, the
passage to the orb); the orb at 3,1 smashed; [4CC3] poked from 1 to 3 in both games, a walk until the next patrol
(WRAITHS AND WERETIGERS MOVE IN FOR THE KILL!), won: the geas lifted (MAGIC SHIMMERS ..., GIVE_EXP 50000 cut to
EXPERIEN), three steps later the servants' skull; 4,2's bedroom silent entered facing south ([C04D] the facing: it
speaks facing north only); 4,3 GUARDS CLOSE IN ON YOU!, won, MORE GUARDS ... WILL YOU RETREAT? NO, the second fight,
won; 7,3 the throne room's two pages (no patrols once [4CC3] reaches 4); 8,2 the chandelier; 8,1 Soth's throne, the
skull, the panel, the tunnel declined; east: 11,2 YOU HEAR MANY VOICES ... LISTEN ENTER (Up keeps the member, Right
lights ENTER), the clerics' altar room and fight (4098 XP each, treasure: the loot menu, VIEW, TAKE's item list, THERE
IS STILL TREASURE LEFT ... NO), THE PRIESTS LIE DEAD ...; 13,3 the huge sword (TREASURE 0,0,0,1,18: a find page, 171 XP
each; TAKE straight to the list, TWO-HANDED SWORD taken by SIR LOIN); 13,6 the coffins, 12,7 the fastened coffin, YES:
the vampire's fight (2493 XP each, no treasure); the barracks: 13,9 facing south, 12,9 the straw and S.A.'s amulet;
13,14 the vinegar room (facing east only); 14,0 the staircase: A MAGICAL BARRIER REPELS YOU (the second floor waits for
[4CB8], a powerful magical item from elsewhere); back to the throne: the tunnel, LENORE leaves, DURFEY goes with her
(REMOVE_MEMBER), NEW_ECL 64: THE TUNNEL ENDS INSIDE A COFFIN in the Cerberus graveyard's mausoleum (ECL2.64, compared
by Combat 234). After DURFEY's removal the current member is LUNA TICK, the one above him (lit row 5, her VIEW f/jo1;
Pools' REMOVE_MEMBER keeps the member that becomes current). **No difference:** every frame of ha0-jg1 (417 in oursH, oursH2, oursJ) equals the original's outside ours'
mini-map but the HP digits (the gate's DAMAGE dice: the list and two VIEW pages, go4 and if3). The tunnel's frames
(jh-jo) by keysK: equal up to LENORE's leaving (jk2). **Difference (15), main path, fixed:** DURFEY goes with her
(ECL3.96 0x890C LOAD_CHAR [7F79], 0x8910 REMOVE_MEMBER): the original takes him off the list at once and LUNA TICK,
the member above, is lit and current after the script (f/jl0, jn0, her VIEW jo1); ours printed NOT BUILT YET:
UNHANDLED REMOVE_MEMBER and kept him (oursK jl0, his VIEW jo1). Pools' EclDump (Talonius' eclvm.pas with
chargen.pas RemoveCreature, read only) is Curse's DUMP: ours' NPC_REMOVE arm now takes REMOVE_MEMBER (ecl_vm.gd; the
name in Death Knights' and Pools' ecl.json). After the fix (oursK2) all 45 frames jh0-jo2 equal but one HP digit on LUNA TICK's VIEW (jo1, the dice). ECL2.67
0x9C9F (the graveyard) is the only other REMOVE_MEMBER in Death Knights' scripts.

**What sets [4CB8], and the way to the keep's second floor (Combat 236, lab combat236; the original on :90, ours by
the same keys from the original's own saves):** Combat 235's "no block sets it" was a misreading: **ECL3.82 0x8C97
WRITE_MEM 1, [4CB8]** (with 0x8C91 [4BFB] 1, no area map) is the voice in Voice Wood's hall (12,7, event 10): 'WELCOME.
I HAVE WATCHED YOU.', journal 39, DO YOU AGREE TO DESTROY SOTH? YES: the word DENISSA, 'WITH THE ROD GOES SOME OF THE
MAGIC ...', GIVE_EXP 50,000. The "powerful magical item" is that rod (the Rod of Omniscience, ECL3.82 0x8926). **The
game's order:** Voice Wood opens from Dulcimer (ECL3.81, the "strange town" at the map's 31,5) once its lich is gone
([4CAF] 2; the gateway at 15,8 facing E, 0x96F7), and its hall only with the chant ([4C4A] 2, ECL3.82 0x8D1D, else
'YOU DON'T KNOW THE CHANT' and out to a random map square), which Kalaman gives (ECL1.32 0x8EB5: Ariela's troops'
captive, after the Ariela fight's [4C4A] 1 at 0x94B6). Slot H's [4C4A] 1 was a poke (Combat 233), so Kalaman's Ariela
fight and captive are not compared yet (main path, open); here [4C4A] was poked to 2 in both on entering Voice Wood.
**Walked and compared** (the map's encounter RANDOM 0x8B20, Dulcimer's town fights 0x86DD, the keep's patrols 0x854A
and the second floor's wanderers 0x82D6 pinned off in both; fights won by Alt-X / autowin): from the graveyard's exit
(8,15 S; it leaves to the map at Dargaard Keep's 22,3, where the party came in by the tunnel) to the map, saved there
(slot J); the map to Dulcimer (Cerberus' and the graveyard's prompts, NO); **Dulcimer** (b0-b149): the entry text, the
lich mayor's greeting on the 5th step (7,11; YES, its rules), the gateway's barrier and the spectre (YES: [4CB4] 2),
the tavern and inn signs, the town hall door (7,5 facing N, YES), the mayor's sign, his door (6,0 facing W: AND
CONFRONT THE LICH?), the lich's fight (9579 XP each; loot: VIEW, TAKE's list, EXIT, THERE IS STILL TREASURE LEFT ...
NO; THE LICH'S BODY LIES IMMOBILE ... [4CAF] 1), the wind's three lines by its step count (A BRISK BREEZE at 7,8: arrows
ignored at its prompt), the garden, the asparagus, the mound at 2,13 (DIG? YES: the phylactery, the undead collapse,
GIVE_EXP 50,000: CONGRATULATIONS ... EXPERIEN kept, [4CAF] 2), back to the gateway (ENTER VOICE WOOD? YES); **Voice
Wood** (b149-b209): the entry text, the sprite at 1,8 (journal 4), the black wizard's mages and undead at 8,7 (fight,
loot as above), the vines at 9,7 and 9,6 (DAMAGE 208,1,6,3,0 on all six, PRESS ANY KEY between pages; LUNA TICK's
line has two spaces, her name's own), the forest chamber at 10,6 (ATTACK MOVE: MOVE, 'YOU HAVE PROVEN YOUR VIRTUE'),
the voice (above), Enter in move mode to the walking menu. **No difference:** all 206 of ours' frames of b0-b209 equal
the original's outside ours' mini-map, the place line (the clock a minute behind per Alt-X fight, known) and the
vines' damage digits (the dice, b183-b192), but one: **b126 (open, display, main path)**: at Dulcimer's 2,13 turning
from W to N (the fence ahead), the original draws the fence top's stripe from the view's left edge (x 24-31, y 64:
brown, red, grey, black); ours starts it at x 32 (sky to its left); b125 and b127 equal. Not seen again yet: wants a
second DOSBox look at 2,13 N before any change. Then out of Voice Wood by 13,0 (THROUGH THIS ARCH ... THE FOREST NORTH
OF DULCIMER, the map's 31,3; the hall's events silent with the rod) to the keep's 22,3, saved there (slot I; the SAVE
asked the Rule Book's word, answered); **the keep** from slot I (d0-d110): in by the drawbridge, the walk to 14,0, A
CURVING STAIRCASE ... CLIMB THE STAIRS? YES: NEW_ECL 97 (no barrier now). **No difference:** 110 frames d1-d110 equal
(d0: the original had just come back from SAVE, ENCAMP lit; ours had just loaded, MOVE lit: not a difference).
**The second floor (ECL3.97)** in the original (d110-d240): the guards' fight at the stairs (the rest retreat west),
the portcullis at 5,3 (A HUGE PORTCULLIS ... IMPERVIOUS; the step dropped), the vampires at 4,2 (SNEAK PAST: the
script moves the party to 3,2 and 2,2 with CALL 0x2DCB, the lever room's text; [4CCC] 1), the floor lever at 1,1
(PULL? YES: [4CCC] 2), the portcullis passed (its line not left on screen after the step), the guards at 5,5 (fight;
the freed clerics), the flesh golems at 3,5 (fight; [4CCC] 3), the wall lever at 3,3 ([4CCC] 4), the second portcullis
at 2,7, the cell guards at 5,9 (fight), Sturm's altar at 14,13 (two pages, the priests' fight, loot, the body to the
clerics: a page broken by PRESS ANY KEY TO CONTINUE, [4CCB] 4), then to the stairs up at 8,14 (A DARK STAIRCASE
SPIRALS UPWARD ... CLIMB THE STAIRS? NO). Ours from slot I by the same keys (oursE, 231 frames of d0-d240): equal but
**difference (16), main path, fixed: the pile after the guards at 5,5** (d164, d165; ECL3.97 0x851C LOAD_MON 66, 2):
the original lists BRACERS, QUARTER STAFF, 8 DARTS, 8 DARTS, QUARTER STAFF, BRACERS; ours had no darts. Monster 66's
third item (MON1ITM 66 #2) is 8 DARTS of price 0, and ours ran Pool's rule (Pool's GAME.OVR 0x5693-0x56B3: a price-0 item goes on
the pile only on a d10 of 1-3, at most 8; both kept is 9 in 100). The rebuilds of Death Knights' neighbours put every
item on the pile (Talonius' Silver and Pools postcbt.pas DetermineLootExp, read only; Pools leaves out item type 73),
as ours' Curse and Silver Blades already do: game.json `monster_items_all` true (spoils.gd). Dulcimer's and Voice
Wood's piles (monster 68: every item priced) were equal before. After the fix (oursE2, the same keys) all 230 frames d1-d240 equal (d0 as above).

**The keep's third floor and the game's end (Combat 237, lab combat237; the original on :90, ours by the same keys
from the original's own save):** the original saved at the second floor's stairs up (ECL3.97 8,14 E; slot G, the old
SAVE folder in combat237/savebak; ours combat237/dkgameG), the wanderers 0x82D6 pinned; ECL3.98 has no RANDOM. Walked
(g0-g176): out and back onto 8,14 (CLIMB THE STAIRS? YES, NEW_ECL 98: YOU REACH THE TOP FLOOR ...; the stairs down's
prompt at once, NO); the voice at 5,13 (TWO OF THESE DOORS LEAD TO DEATH); the south door to 3,14 (A FLASH OF LIGHT
... SOLID ROCK, [4C07]); the voice again at 1,12; the door north at 2,10 (the flash); 'SOOO,' at 2,6; **Lenore** at
1,4 (four pages, LENORE FALLS IN PLACE BEHIND THE PARTY: no line in the party list); the flash at 1,3 (Up at its PRESS
BUTTON page ignored); the arrow slits at 1,2; east along row 1 and south to 7,6, where a step south into **the spiked
doors** (a blocked move: the event tests the wall's facing, [C04D]) gives Lenore's warning and OPEN DOOR / LEAVE
(LEAVE: YOU LEAVE THE DOOR ALONE.; Enter in move mode at 7,6 first gave the walking menu); the secret way by 8,5 north
to the dirty passage (10,3, 9,6, 10,7: three pages); the statues at 10,11 (IGNORE THEM); **Durfey** at 11,11 (two
pages, THE STATUES ... LUMBER THROUGH THE DOORWAY!, the fight: 6913 XP each; the pile LONG SWORD, SHIELD, SOLAMNIC
PLATE; EXIT, NO; his last page); **Soth** at 12,6 (the page, the fight, no pile; DO YOU STRIKE HIM WITH THE ROD OF
OMNISCIENCE? YES; two pages; LENORE LEAPS ... STOP HER? YES; three pages: Kitiara); NEW_ECL 48: the High Clerist's
Tower, the Knights' Council (eight pages), then the walking menu at 2,1. **No difference:** all 173 of ours' frames
equal the original's (oursG g0-g142, oursG2 g0-g176; fights by autowin, so the original's fight screen and Alt-X
frames g134-g135, g157-g158 have no counterpart). Not walked: the weretigers' doors (3,13, 3,10), the false doors'
burst (4,12, 1,11 north), OPEN DOOR at the spikes, ATTACK and TALK at the statues, the dead end's wraiths (9,14),
14,13 and 13,2, NO at the rod or at Lenore, ECL3.99.

**b126, closed (Combat 237): the 3D view wraps by the loaded script, not the map.** Second look: slot J again by
Combat 236's keys (j0-j126 pixel-equal to b0-b126, so the same state), at 2,13 turning W to N the stripe at screen x
24-31, y 64 again (f/j126, and f/j126b three seconds later). It is the far row's filler at view x 0-7 between the far
walls of 0,11 and -1,11: the original reads -1,11 as 15,11 (wall 8 facing N) and draws it. Ours did not wrap because
game.json `view_unwrapped_blocks` [0, 80] (Combat 233, from Cerberus) was matched against the map's id, and Dulcimer
(ECL3.81, likewise ECL3.84) runs on Cerberus' map 80. The rebuilds test the loaded script's id (Talonius' Pool
view3d.pas MapSquare, Curse, Silver and Pools GetWallType, read only), so Cerberus (script 80) stays unwrapped and
Dulcimer wraps. Fixed in main.gd (the script's block; the map's id only before any script). Ours' view at 2,13 N with
the wrap differs only in view row 40, x 0-7: 6 4 8 0 6 4 8 0, the original's pixels (combat237/probe).

**Kalaman: Daine, Ariela and the captive (Combat 237, lab combat237 f/k0-k169; ours oursK by the same keys):** no
save holds the state before them (every slot has [4C57] 1: the gaunt man's chain in ECL1.33, 1 to 4 by way of the
Dragon Pit, is not played), so both started from slot H (the map at 6,15) with pokes: the map's square 26,1 (Left onto
Kalaman's 25,1: YOU ARE OUTSIDE THE CITY OF KALAMAN. DO YOU ENTER? YES: CITY KNIGHTS GREET YOU.), then in ECL1.32
[4C57] 4 and the street RANDOMs 0x8402, 0x843E, 0x84A9 turned to WRITE_MEM 99 (ours by code=, the same bytes; ours'
rnd= takes only values up to the top). Walked: the bazaar gate, three CUT THROUGH? YES (VANDALS! THIEVES!), at
12,5 THEY ARREST YOU FOR DISTURBING THE PEACE. and YOU ARE RELEASED. at 10,13 (the clock past 1:00); the signs, the
storeroom, the inn's line; **Daine** at 15,3 (event 29, 0x90AB: DAINE'S COMPANY MEETS YOU., 'WHAT NEWS?' DO YOU SHOW
HIM THE EARRING? YES, journal 46, the shout, the party moved to 15,0 W, ARIELA STANDS OVER DAINE'S BODY., PICTURE 6
and 'CURSE YOU ...' with its pauses, journal 25); **the aides' fight** (a page USING LEADERSHIP ABILITY / SIR LOIN
LEADS DURFEY. before it, as before every fight here; loot EXIT, NO); MAJOR TEMS, BEFORE YOUR EYES...,
**ARIELA TRANSMOGRIFIES!** and her fight (the pile 1000 steel and an ELIXIR OF YOUTH: TAKE's list, EXIT, NO; GIVE_EXP
50,000 shows no page; YOU SPOT SOMETHING., journal 32, A CRY TO THE SOUTHWEST!); back past Daine's door (silent) to
**the captive** at 0,11 (event 23, 0x8E53: ARIELA'S TROOPS HOLD A MAN. goes straight to the leadership page and the
fight; the pile BANDED MAIL, DART; THE CAPTIVE IS NOT SEBAS, BUT A YOUNG MAN.; HE ASKS, ARE YOU NAMED <a member>
(RANDOM 0x8EFE over the party: the original took MOONSHINE, ours pinned to member 4); YES: 'MESSAGE FOR YOU.', journal
36, HE TEACHES A CHANT THAT WILL HELP YOU IN DULCIMER. ([4C4A] 2), CONGRATULATIONS ... EXPERIEN). **No difference:**
all 166 of ours' frames equal the original's (fights by autowin, so the fight menus and Alt-X frames k91-k92,
k101-k102, k156-k157 have no counterpart) but k0 (the map marks the position poke leaves: the original keeps the old
square's mark) and five frames of event 16 (0x8B88: a RANDOM 4, 0 gives CITIZENS STROLL IN THE LANE.; not pinned: the
original rolled it at k64-k66 and k73, ours at k128-k130). Not walked: NO at the earring or the captive's name, the
gang (0x8BCE), the thugs (0x843E pinned), the street scenes (0x8402 pinned).

**The rest of the keep's second floor (Combat 237, lab combat237 f/s0-s212; ours oursS by the same keys from slot
G):** the vinegar room at 4,12 (a page), round by the altar (14,13, silent) to the torture chamber at 2,13 (a page),
the cells (3,8: THE REMAINS OF A FORMER PRISONER ... SAFE PLACE TO REST., a page; 8,9: ANOTHER DECEASED PRISONER, the
line only), the tome at 13,9 (READ INCANTATION? YES: MAGIC ... DISSIPATES WEAKLY. while [4CCD] is 0), **Sebas** at
8,7 (two pages and journal 54, [4CCC] 7), **the prisoners** at 14,2 (ATTACK / WATCH: WATCH, THE EVOCATION IS
COMPLETED ..., THE PRIESTS SPOT YOU ..., a second key after the sprite, the fight; the pile of six MACE, SHIELD and
PLATE MAIL sets; the prisoners' two pages: Cerberus under attack, [4CCD] 1), the tome again (the rats turn back into
people, GIVE_EXP 50,000 with no page), the linen cache at 7,3 (WILL YOU LOOK CLOSER? YES: YOU FIND A CACHE OF MAGICAL
ITEMS!, the find page with 1466 XP each, PLATE MAIL, RED MU SCROLL, WAND, POTION, NECKLACE; EXIT, NO). **No
difference:** all 211 of ours' frames equal (the fight's menu and Alt-X frames s146-s147 have no counterpart). Not
walked: ATTACK at the prisoners, the lever room 2,2, the stairs down 8,1, the rest of the cells.

**The gaunt man's chain in ECL1.33 (Combat 238, lab combat238 f/h, i, j, k; ours oursH, oursI, oursJ, oursK by the
same keys from slot C):** slot C stands at 12,10 S with the candle's walk done ([4C0F] 1, the whisper count [4C06] 9,
[4C15] 8). The hiding man is event 35 (0x9155): the count must equal the table at 0x9D60 by [4C57] (9, 9, 10, 10);
then A DOOR IS REVEALED!, PICTURE 86, the party a square on. Walked: **0 to 1** (h0-h20: CRINGING ..., TALK WAIT GO,
TALK, GOOD, YES, YES, WHO picks the lit member (LUNA TICK, Up at the walking menu having stepped the member), journal
66, GIVE_EXP 25,000 with no page, the walk back a square); the branches (i0-i24: WAIT, EVIL back to the corpse menu,
NEUTRAL, NO back to it, NO at WOULD YOU DIE: 'WISE.'; k0-k27: GO leaves with [4C07] 1, and the next visit starts at
HE HESITATES); then by pokes at 12,10 ([4C0F] 1, [4C06] 9 or 10, ours mem= the same): [4C57] 1 with [4C68] 1 'WHY ARE
YOU BACK? GO TO THE TOWER!'; **1 to 2** with [4C68] 255 (i40-i48: SOTH HAS STURM!, the Dragon Pit's map, journal 37,
[4C7C] 1); 2 again: GO TO THE PIT!; **2 to 3** with [4C7C] 255 (i64: silent, the door stays shut, [4C0F] stays 1);
**3 to 4** at Sebas' hideout 12,14 (event 22, 0x875D: KILL THE FRIENDS OF SEBAS! has no wait: the fight at once; 4133
XP each, the pile LONG SWORD, RED MU SCROLL; the party back on 13,14); **4 to 5** (YOU ENTER SEBAS' HIDEOUT., IT IS
EMPTY ..., the earring, ARIELA'S!, PICTURE 6); 5 again: the two pages only. The whisper pages (WHISPERS GET LOUDER.,
WHISPERS FADE AWAY.) eat the arrows sent while they wait, in both. **No difference:** all 133 of ours' frames equal
(the fight's menu and Alt-X frames j30-j33 have no counterpart). Kalaman's Daine without the poke: not played (the
chain reached [4C57] 4 only by pokes).

**The Dragon Pit, ECL2.50 (Combat 238, lab combat238 f/p0-p281 and q0-q168; ours oursP, oursP2, oursQ by the same
keys from slot H):** slot H (the map) with [4C57] 2 and [4C7C] 1 poked and the party put on 6,2: Left onto the cave
(5,2), YES. The wanderers' RANDOM 0x822D pinned 99 (ours rnd=). Walked: MUSTY CAVE and Maya's two pages at 15,8; the
door Sebas described at 13,2 (Maya leaves, [4C80] 4); the temple's door 10,2; **the wights** at 11,0 (the leadership
page, 737 XP each; SIR BREGEN's page, as Durfey is in the party); the vestments 10,4; the skeletons' room 8,3; **the
dread wolf** at 9,5 (two pages, the fight, 2470 each); the altar 9,7 (a find: 2092 each; CLER SCROLL, WHITE MU SCROLL,
SHIELD, PLATE MAIL; left); **the temple's shapes** 2,6 (1314 each); the corridor 1,4; **Spark** at 2,9
(INTERROGATE: his tip; FREE DRAGON); the cave's mouth 15,14 (the smoking pile, NO: YOU WISELY STEP BACK ...); **the
skeletons grooming nightmares** 14,11 (2701); **the barracks** 15,12 (2746); Sir Karl at 4,12 and at the corner 3,10;
**the dread wolf again** (3665; his last page, [4C81] 1); the courtyard 6,8 (four pages, **the death dragon**: 1285
each; the Dragonlance's page, the find (285 each, TAKE's items only), [4C7C] 255, CONGRATULATIONS THE PARTY GAINS
EXPERIEN cut short in both); the lair 11,8 (38314 each, JEWELRY 100, GEMS 100, STEEL 10000); the rope bridge 12,6
(YES: across to 12,4), the precipice's two pages and LUCKILY, THE ROPE BRIDGE IS STILL HERE (NO); out at 15,8 (YES)
to the map's obelisk (two pages) and the cave's question (NO). Second walk to Spark (q): LEAVE gives his last words and
the dread wolf's page, and no fight while the wolf lives; the slope's YES with Spark not freed: ENERGY ERUPTS ..., one
roll for all seven (DAMAGE 224: the whole party, no save; 18 each in the original). **Two differences, fixed (Death
Knights only):** (1) the coin list ran STEEL, GEMS, JEWELRY; the original's runs from JEWELRY down (f/p245; Talonius'
Pools money.pas TakeMoneyMenu puts each kind before the last, read only): game.json coin_list_high_first, as Silver
Blades'; (2) Esc from the coin list lit ITEMS on TAKE: MONEY ITEMS EXIT; the original lights MONEY, where the list's
SELECT left the one shared light (f/p246), as Esc from the item list already did (treasure_screen.gd, loot
list_exit_keeps_light). Else all of ours' frames equal but p2 (the map mark a position poke leaves, as Kalaman's k0).

**The keep's untried branches (Combat 238, lab combat238 f/r, t, u; ours oursR, oursT, oursU by the same keys from slot
G):** second floor (r0-r140): the lever room at 2,2 (its page only: [4C07] is already 1 in slot G, so not the vampires'
line); **ATTACK at the prisoners** 14,2 (YOU RUSH FORWARD ..., the sprite's key, the fight at once with no leadership
page (Durfey not in the party), the pile, EXIT, NO, the prisoners' two pages). Third floor (u0-u203): **the weretigers**
behind the doors at 3,13 (DERISIVE LAUGHTER ..., HALF-STARVED WERETIGERS ..., the fight with no key after the sprite)
and 3,10 (one page); the flash at 3,14 and at 2,10, the voice at 1,12; Lenore, the arrow slits, the dirty passage;
**ATTACK at the statues** 10,11 (THE STATUES BECOME FULLY ANIMATE ..., the fight; again: THE STATUES THAT ONCE FLANKED
THIS DOORWAY LIE IN PILES OF RUBBLE ...); **Durfey without the statues** ([4C02] 2: no LUMBER THROUGH page); **the
wraiths' dead end** 9,14 (YOU'VE REACHED A DEAD END., WRAITHS SCREAM ..., the fight; again: the dead end's line only).
**No difference:** all 137 + 194 of ours' frames equal (fight menus and Alt-X frames without counterpart). The false
doors' burst (t0-t26: a blocked step west at 4,12; the on-move entry tests the facing): THIS FALSE DOOR GIVES OUT A
BURST ..., DAMAGE 210 (the whole party, one 8d4 roll, a save for half: SIR LOIN and AXEL GREASE 15, BAND AIDA and BOO
BEGONE 30, MOONSHINE (18 HP) and LUNA TICK (11) DIES: more than 10 past their HP), MAD LAUGHTER FILLS THE ROOM.; ours
by the same keys: t0-t21 equal, then the dice (ours rolled 20 with other saves: one roll for all, half on a save, so
nobody died and a third page of hits followed). Not walked: OPEN DOOR at the spikes (WHO, then razors), TALK at the statues, NO at the
rod or at Lenore.

**The keep's third floor, the last branches (Combat 239, lab combat239 f/v0-v241; ours oursV by the same keys from slot
G, srcU = the worktree after f0beccb4 + the lab keys):** v0-v154 Combat 238's walk u to the statues (ECL3.98 0x8811);
**TALK** (THE YELLOW LIGHT FADES ... MOTIONLESS AND SILENT., [4C02] 1); away and back: THE STATUES ON EITHER SIDE OF THE
DOOR ARE MOTIONLESS.; **Durfey with the statues standing** (0x8AC5's IF_EQ chain: [4C02] 3, LOAD_MON 30, THE STATUES
FROM THE OTHER ROOM LUMBER THROUGH THE DOORWAY!, the fight; the pile's question here is Death Knights' own ... CLAIM
YOUR TREASURE?); the dirty passage's three pages (event 16's page eats three arrows in both); **the spiked doors** from
the north (event 20, a blocked step S at 7,6: POISON-TIPPED SPIKES ..., WHAT WILL YOU DO?, **LEAVE**: YOU LEAVE THE
DOOR ALONE., [4C06] 1; again: THE SPIKE-COVERED DOORS REMAIN CLOSED ..., **OPEN DOOR**, WHO OPENS THE DOORS?, HIDDEN
RAZORS ..., DAMAGE 160, 10, 3, 1, 0, YOU'VE MANAGED TO OPEN THE DOOR., the party through at 7,7); the far side's event
22 with [4C06] 2 says nothing. **No difference:** 236 of ours' frames equal (the fights' menu and Alt-X frames without
counterpart) but v229, the dice: DAMAGE 0xA0 hits a member by a die, not the WHO's pick (Talonius' Pools eclvm.pas
EclDamage, read only): the original BAND AIDA 18, ours AXEL GREASE 16. Not reachable from slot G: NO at the rod and at
Lenore (ECL3.98 0x8D7A, 0x8E77, after Soth's regeneration: needs a save at the finale).

**The list kept as DAMAGE drew it (Combat 223, lab combat223; the original's frames combat221 f/g33-g51):** ECL2.49
0x8DE0 LOAD_CHAR DURFEY, DAMAGE 160, 8, 6, 0, 128 (DURFEY lit), ..., 0x8E1E CLEAR_TEXT_EXIT: the original keeps DURFEY
lit over the walking menu (g34) through M, Left, Right and Esc in move mode (g40, g41, g42, g50); VIEW (g51) is SIR
LOIN's, the walking member. Pools' EclRedrawExit draws the view and the place line, not the list, then EclExit puts the
member back; MapMainMenu draws no list for MOVE, a turn, leaving move mode or any other key in move mode (Talonius'
Pools eclvm.pas, eclmenu.pas UpdateEclDisplay, explore.pas, read only; Silver's MapMainMenu the same). Built: ecl.json
exit_keeps_list (Curse's, main chat 222), CLEAR_TEXT_EXIT keeps it as EXIT does (ecl_vm.gd _restore_pick_keep_list),
and in a move-mode game MOVE and the keys in move mode leave the list (main.gd _move_key_keeps_list; Silver too, from
the code). Ours g33-g50 equal the original's but for the dice's HP digits.

**The walking CAST (Combat 223, lab combat223; the original on :90 from slot G, BAND AIDA's CURE SERIOUS WOUNDS):**
CAST SPELL ON WHOM offers SELECT alone, no EXIT (f/cg3, a second look f/cw2; Pools' rebuild's SelectChar offers
Select Exit, DKK shows only SELECT), and Esc there backs out to the spell list with the spell lit (cw3); Pool's Esc
keeps the question with the light off. After the cast the list again, (2) (ch0: ours the same). Leaving the list,
the walking menu lights CAST again (cw4; ours lit AREA: the walking light kept across ENCAMP only). Built: menus
whom_select_only (camp_screen.gd _whom_words), and walk_light_kept across the walking CAST (main.gd). Ours' w0-w4
equal the original's cg2, cg3, cw3-cw5 but for the spell's count (the runs' states differ).

1. **The pack** `content/deathknights/` (lab only until Jeremy's word): `game.json` (files by disk, **one monster set**
   MON1, CPIC1 only, the start script), `ecl.json` with **Pools' table** in "ops" (section 4) and the CALL keys
   **0x2DCB** (62 uses: Silver Blades' refresh key, not Champions' 0x2E10) and **0xC01E** (7, the step, as Champions),
   `record.json` (section 2), then `areas.json` and `wall_marks.json` as blocks are walked. Small once the handlers
   exist.
2. **The script machine's new handlers** (the prerequisites' first table). Medium; the main path: WAIT_KEY,
   CLEAR_TEXT_EXIT and YES_NO are in nearly every event.
3. **The character as four files** and its 216-byte record in memory (section 2): reader, writer, `record.json`.
   Medium.
4. **The saved game .PTY and the vault** (section 3). Medium. **The .PTY written (Combat 223)**; the vault too (Combat 224).
5. **The two-line mixed-case menus** (the prerequisites' third row): every menu. Medium.
6. **The Champions import:** LOAD SAVED GAME then CHAMPIONS, or ADD CHARACTER from DEATH / CHAMPIONS (*book*,
   krynn-plan 1b); the GOG copy's `SAVE_CH` folder is where Champions' saves go (its `read.txt`: "Place your Champions
   of Krynn saves in here") and `DKK.CFG` names both folders (`C:\SAVE\`, `C:\SAVE_CH\`) (*files*). Ours has Champions'
   record (content/champions/record.json) to read from. Medium.
7. **Combat:** the one-menu-two-lines, GUARD, DELAY, BANDAGE, SPEED (all in the menu string, *files*); the undead (the monster list below), death knights' rules (krynn-plan 1b); YELL as Champions. Medium to
   large, Combat lane.
8. **Pictures** (section 1): CPIC1, BIGPIC, BACK, SKYGRND and TITLE blocks decode with our EGA reader; PIC and SPRIT
   blocks don't (**open**: a header our reader doesn't know). Small to medium.
9. **Music:** MUSIC.DAX (8 blocks). Ours plays none (Jeremy, 2026-12-19, for the Krynn builds).

## 1. Data files and formats

- **The same DAX container** (*files*: `dax.py check`, 631 blocks, 0 size mismatches). Files by disk 1-3 for ECL, GEO,
  WALLDEF 1-5, PIC 1-7, SPRIT 1-4, BIGPIC 1-3, 8X8D 1-5, BACK 1-5.
- **One monster set, MON1 only** (Champions: MON1-3) with a new fourth file: **MON1CHA** 64 records of **216 bytes**,
  **MON1WIZ** 14 records of **220 bytes** (only some monsters: ids 14 LICH, 20 VAMPIRE MAGE, 21 VAMPIRE CLERIC, 40, 49,
  50, ...: the casters' spell half, as a character's .WIZ), MON1ITM (63-byte items, 2-6 each), MON1SPC (9-byte effects)
  (*files*). The monsters: NIGHTMARE, SKEL WARRIOR, the dragons (blue, black, red, death, spectral, undead), ARIELA,
  UNDEAD BEAST, UNDEAD ROC, ZOMBIE MINOTAUR and MASTODON, SKELETAL GIANT, LICH, SPECTRAL MINION, WRAITH, WIGHT,
  SPECTRE, VAMPIRE (and MAGE, CLERIC), GHOUL, GHAST, DREAD WOLF, FIRE MINION, DEATH KNIGHT, WHISPER SPIDER, HELLHOUND,
  FLESH and IRON GOLEM, WEREBOAR, WERETIGER, SIVAK, FIRE LIZARD, RHINO BEETLE, WYNDLASS, VODYANOI, HATORI, KUO TOA, ...
  (*files*: the first 40 records' names).
- **CPIC1 only** (106 blocks), as Silver Blades and Champions (P238: `game.json cpic_file` 1 already exists in ours).
- **Combat tiles:** DUNGCOM, WILDCOM (one block each); COMSPR, CHEAD (56), CBODY (128) (*files*).
- **New beside Champions':** BACK1-5, SKYGRND (2 blocks), ITEM0 (one 1,632-byte block), MUSIC (8 blocks), SOUND (one
  14,064-byte block) (*files*). `ITEMS` 2,050 bytes, as Champions'. `DKK.CFG`: `E` (EGA, 16 colours), `A`, `M`, the two
  save folders (*files*).
- **GEO** blocks 1,026 bytes as before; GEO1 holds 32, 33, 34, 36 (*files*); Pool's layout (a 2-byte header, then the
  N/E nibbles, S/W nibbles, flags, doors: the borders line up only so; Combat 210).
- **The walls (Combat 210, seen):** one wall set of 15 walls at a time (Pools'), **a WALLDEF block by id** in whichever
  WALLDEF holds it (1: 1; 2: 3, 4; 3: 5, 6; 4: 2; 5: 7), **its tiles 8X8D<n>'s block of the same id, 256 of them, a
  wall's byte indexing them directly** (Pool's list starts with a clear tile and 8X8D1 block 203's 45); a block of 256
  tiles holds 255 in its count byte (8X8D1 block 1: 8,209 bytes). The save keeps the set at 0xA08 (the outpost's C 1,
  disk 2's I 2, disk 3's J 7); every LOAD_FILES passes 127 for the walls, so **which set a map wants is open** (a new
  game starts on 1). DOSBox (lab combat208/dlab, the Coach's slot C at the outpost, 6,9 turned S, W, N, E: combat210/cap
  m2-m5, turns_vs.png with ours under): the same walls and doors in every facing. **Still DKK's own and not ours yet:**
  the view's ceiling and floor (grey with wooden beams indoors: BACK / SKYGRND, ours draws Pool's sky and ground), the
  view's box (smaller, double-lined) and the screen's frame, the mixed-case menu on row 24.

## 2. The character

- **On disk, four files a character** (*save*): `.GAM` **216 bytes**, `.WIZ` **220 bytes**, `.JNK` the items (252 =
  four 63-byte items in slot A's), `.EFF` the effects (9 bytes each). Pools writes **one** file a character (record,
  items, effects in it: *rebuild*, saveload), so the split is DKK's own.
- **.GAM:** the name at 0 (length byte first), **the abilities in pairs from 0x10** (SIR DRYDEN 18/18 13/13 17/17
  17/17 17/17 16/16, then 0x1C-0x1D the exceptional Strength 0x36 0x36 = 54) (*save*), as Champions'.
- **In memory** (*Player*, Players 420-421, DOSBox): the record is 216 bytes; HP max 0x28, the item list 0x7D (Pools'
  item records: name, next at 42, type 46, plus 50, readied 53, weight 55, count 57), **a far pointer at 0xC2 to the
  casters' spell block** (null for a non-caster), the next member 0xB9, status 0xC7, THAC0 0xCB,
  AC 0xCC (60 - v), attacks from 0xCE, HP 0xD6, the effects pointer 0x3A. **Status is Pools' numbering** (Combat 208,
  DOSBox: 5 put BANDAGE on the menu, and bandaging set it to 4, unconscious; section 7).
- **The four files are memory written out, byte for byte** (Combat 208, DOSBox, lab combat208/dlab `recs.py`, `jnk.py`,
  `eff.py`; slot F and, the second look, slot J, all six members each): **.GAM** = the 216-byte record; **.WIZ** = the
  220 bytes at the record's 0xC2 pointer; **.JNK** = the item chain from 0x7D, 63 bytes an item in chain order (slot J:
  16, 11, 7, 14, 15, 9 items); **.EFF** = the effect chain from 0x3A, 9 bytes an effect, **its next far pointer at +5**.
  A member with no spell block has **no .WIZ** (AXEL, the fighter: pointer null, no file) and one with no effects **no
  .EFF** (SIR LOIN in J). **The files keep the far pointers** (0x3A, 0x7D, 0xB9, 0xC2, the items' +42, the effects' +5)
  as they were; on load they came out equal to the live ones (J: no byte differs; F: only 0x3C, the effects pointer's
  segment, one higher in the file). Our reader must rebuild every pointer and our writer should write some value there
  (the original's own values: **open**, they need a save made in our engine loaded in DOSBox).
- **.WIZ's map** (slot F, read from SIR LOIN the knight, BOO the cleric, MOONSHINE the mage; *save*, likely, **open**
  until a spell is memorized or cast and the file compared): **0x00-0x49** a list of spell numbers filled from the end
  (BOO's from 0x31: 3 3 3 3 3 3 0x17 0x17 0x19 0x19 0x19 0x1B 0x29 0x29 0x29 0 0x2A 0 0 0x3A 0x3A 0x3A 0 0x47 0x66;
  MOONSHINE's from 0x3A: 0x8F x3, 0x15 x2, 0x22 x4, 0x2F x2, 0x31, 0x57, 0x58, 0x5C x2): the memorized spells;
  **0x4A on** bytes of 0 and 1 (the known spells, one a spell number: open); **0xBC-0xC1** six counts for the cleric
  (BOO 7 6 5 4 2 1, SIR LOIN 3 2) and **0xD4-0xD9** for the mage (MOONSHINE 4 4 3 2 2 1): spells a day by level.
- **The memorized list confirmed by a cast and a rest** (Combat 209, DOSBox, slot J, lab combat209 w0-w2, BOO the
  cleric): **casting sets bit 7 of the spell's byte in place**, the list isn't packed: one Cure Serious Wounds, 3 -> 2
  in BOO'S SPELLS IN MEMORY, turned **0x44 from 0x3A to 0xBA**, the first of its three copies (0x44-0x46); the spell
  cast before it from the same menu turned **0x48 from 0x47 to 0xC7**, and the list no longer showed a 5th-level line.
  No other byte of the block changed, nor the .GAM record. **Resting clears the bit, by time**: after 8 hours (21:52 to
  05:52, broken by Soth's dream and NIGHTMARES ATTACK!) 0x44 was back to 0x3A, 0x48 still 0xC7 (the 5th-level spell
  not yet relearnt). Same as Pools' memorized list (a set high bit = to be memorized). Still open: the zeros between
  the entries (BOO 0x30, 0x40, 0x42, 0x43, 0x47), the **SPECIAL** group (BOO's list starts `SPECIAL / SILENCE 15'
  RADIUS` before 1ST LEVEL, likely 0x66) and the known bytes' numbering.
- **The .GAM's fields placed** (Combat 210; `content/deathknights/record.json`, its `_about` lists each): Pools' record
  order (Talonius' Pools types.pas TCharRecord, read only) with the 141 spell bytes and known spells moved to .WIZ, three
  Krynn bytes after the class (0x22-0x24: order, god, robe, as Champions'), eight class levels then eight old levels
  (0x45, 0x4D), and **three coin words at 0x3F: steel, gems, jewelry**; XP 0x62, the class mask 0x6B (fighter 1,
  cleric 2, thief 4, magic-user 8, knight 0x10, paladin 0x40, ranger 0x80). **Seen** (DOSBox, combat208/dlab on :90,
  slot J, VIEW AXEL GREASE, combat210/cap/s6.png): EXPERIENCE 1373724, STEEL 1000, GEMS 262, JEWELRY 123, 118/118, 16
  YEARS, AC -4, THAC0 2, ENCUMBRANCE 1728, MOVEMENT 12, LEVEL 11, STR 18(00): every one at its byte in CHRDATJ1.GAM.
  The second look: ours' sheet of the shipped SIR DRYDEN (combat210/ours/a2.png) from the same table (EXP 210003, STEEL
  500, AC -4, THAC0 11, 1D8+4, LONG SWORD +1, SOLAMNIC PLATE MAIL, 962, 6) against his .GAM. **The original's sheet is
  its own layout** (rows: name and STATUS: on row 1, gender and age / HIT POINTS on row 3, the coins in a right-hand
  box with their names, ARMOR CLASS / THAC0 / DAMAGE on rows 17-19, the two items on 21-22, ITEMS TRADE DROP EXIT on
  row 24): ours draws Pool's: **open** (a screens step).
- **Items** are 63 bytes as Champions' and carry their name as text (`Long Sword +1`, mixed case) (*save*: .JNK).
- Every other field: **open** (the six saves and DOSBox, as Champions' section 2 was placed).

## 3. The saved game, the vault and the import

- **SAVGAM<x>.PTY, 2,913 bytes**, mapped onto memory (Combat 208, DOSBox: slot J loaded and walked into, each run of
  the file found in DOSBox's memory, lab combat208/dlab `ptymap.py`; all ten slots compared):
  - **0x000** the disk (3 in nine slots, 2 in I, 1 in the shipped A) (*files*).
  - **0x001-0xA00: the three cell banks, one byte a cell** (2,560 bytes), found as one run at the far pointer DS:0x8C2D
    (here 4950:0000). **Combat 210: not one bank 0x4B00-0x54FF but Champions' three in a row**: 0x4B00-0x4EFF (file
    1-0x400), 0x7C00-0x7FFF (0x401-0x800), 0x7A00-0x7BFF (0x801-0xA00), as ours' OriginalSave.cell_address order
    (Champions' save holds the same three as words). Evidence: the scripts use no cell 0x4F00-0x54FF (`ecl_stats.txt`:
    0x4BC3-0x4D00 and 0x7B90-0x7FF6 only), and every non-zero byte past file 0x400, in slots A-D of combat208's lab and
    coach3's B, falls on a cell the scripts use (0x7CC3 steel 19 uses, 0x7ED2-3 48 each, 0x7F12 43, 0x7F3E, 0x7F6D,
    0x7FF6, 0x7B90-0x7B96); the 2 bytes J's file and memory differ in (Combat 208's 0x51D2-3) are 0x7ED2-3.
  - **0xA01-0xA05 = DS:0xC073-0xC077**: x, y, facing (0 N, 2 E, 4 S, 6 W), then two bytes (**open**). Second look: F
    reads 10, 11, 2, the Player's door save "10,11 facing E"; J 8, 14, 6 and the screen showed W.
  - **0xA06-0xA07** two bytes not at DS:0xC078 (04 02 in all ten slots; **open**, Pools' order puts the interface state
    and the wall set's id and slot here) and **0xA08-0xA17 = DS:0xC078-0xC087** (16 bytes: 07 0 0 0, then twelve 0xFF;
    slot I, disk 2, has 02 at 0xA08: **open**).
  - **0xA18** the party count (6); **0xA19-0xB60: eight 41-byte names** (length byte first, `CHRDAT<x><n>`, the rest of
    each 41 stale bytes), so 0xA19 + 8 x 41 = 2,913, the file's end: room for six members and two NPCs.
  - Pools' order (*rebuild*, saveload: the bank, the map state, the interface state, the wall set, the count, the names)
    holds, with DKK's sizes.
- **Ours writes it (Combat 223, lab combat223):** OriginalSave._write_pty and _write_spells_file. **0xA06** is the
  interface state before the camp (4 the 3D view, 3 the map of the lands: slot H 3, the others 4), **0xA07** the camp's
  2; **0xA09-0xA17** 0 0 0 and twelve 0xFF in every slot; a save from the map keeps the last 3D square and its byte as
  loaded (H: 6,15 S, 150). **The cell 0x4CF6 counts the saves** (each save adds 1: G's 7 saved again as 8; the ten slots
  hold 0-9 once each, D, G, H 6, 7, 8 in the order Combat 221 saved them). The members: .GAM through RecordMap, .JNK,
  .EFF, and the .WIZ as loaded with the memorized list over it (a cast flags its first unflagged copy in place, a
  rest's memorizing clears the first flagged one: Pools' RemoveSpell, CheckMemorizeDone; another list goes in sorted,
  empty slots first). **Seen:** ours' G and H, loaded in the original, pixel-equal with the original's own over 12 and 6
  frames (the load, VIEW, ITEMS, CAST's list; MOVE, a turn, Esc); after a CURE SERIOUS WOUNDS cast, ours' save of G
  equals the original's own save of G after the same cast, every .GAM, .WIZ and .EFF byte-equal, the .PTY equal but
  for the stale bytes after each name, the .JNK files but for the items' stale next-pointers (ours 0; Pools' load reads
  to the file's end and clears every pointer). Found on the way: the cell 0x4BEA is not the facing (G and H hold 0
  facing W and S; H's load keeps 0), so Esc's step on the map is at the facing (0xC075, which a map arrow sets); DKK
  has no head-portrait cell (0x7EE1 stays 0: ecl.json no_picture_head); PartyMember.to_record wrote DKK's 115-entry
  spell book over the record's saves, coins and levels. The .WIZ's slot counts after a level: TRAIN works them out (section 5,
  Combat 224).
- **VAULTA.DAT** 12 bytes in slot A, all zero (*files*): in Pools, the money pool then the vault's items (*rebuild*);
  DKK's bank at Gargath Outpost (krynn-plan 1b) is likely this file: yes (Combat 213's bank).
- **The vault on SAVE (Combat 224, lab combat224; Pools' saveload.pas SaveGame, read only):** after a deposit
  (TMPVAULT.DAT written at the vault's EXIT) the save renames it VAULT<letter>.DAT; else a save to another letter than
  the vault's copies the vault's file there; the vault's letter is the saved slot's after. Seen: the original's ten
  slots all hold the one 138-byte vault (7600 steel, two items) saved after E's deposit; slot G's VAULTG.DAT edited on
  disk (4321 steel), saved to F from G in the original: VAULTF.DAT = the edited G (f/v11-v21); then VAULTF.DAT edited
  (999), saved to H: VAULTH.DAT = the edited F (v6x-v71; the save word this session WORD # 10 after CIVILIZATION =
  SHOPS). The original's F, H and G put back (cmp-checked). Ours (main.gd _save_vault) the same: load G, save F,
  VAULTF.DAT = VAULTG.DAT (oursS). A session's first load starts clean (the camp has no LOAD; Pools resets the flag at
  the start menu only with no party); ours clears it on every load. **Open:** whether a deposit still pending at a
  later load in the same session goes into the next save (Pools keeps the flag over a load).
- **The vault's keys (Combat 286, 2027-01-02, *seen*; lab combat286 dk/, the outpost's BANK OF GARGATH at 7,5 from
  combat214's slot E, keysV's walk):** VIEW TAKE POOL MONEY ITEMS EXIT and TAKE: MONEY ITEMS EXIT take the loot's
  plain keys: Left / Right move the light, wrapping (k04 ITEMS, k07 EXIT, second look k13; k15, k21-k22), Down / Up
  step the member (k18-k20), Enter takes the lit word (k11 EXIT, k24 VIEW: the lit member's sheet). T lights MONEY;
  Esc or EXIT from TAKE lights TAKE whatever was lit (k02, k05, k08, k11, second look k14, k17): the TAKE Esc item,
  as ours already did (a pile's TAKE keeps the menu's choice too, menu_keeps_choice, Combat 232). **Fixed:** ours
  read Right at the vault's TAKE as M (MONEY's coin list) and ignored the rest (game.json vault plain_keys,
  treasure_screen.gd); ours `dk/u_v2` u01-u24 0 px on rows 23-24 against the 13 paired frames, the member and the
  sheet the same.
- **The Champions import:** section "Ours", item 6.

## 4. The script machine

- **Pools' table** (*files*: 25 blocks, no errors, loaded at 0x8000). Blocks: ECL1 2, 16, 17, 32-36; ECL2 48-51,
  64-67; ECL3 80-84, 96-99.
- **CALL keys:** 0x2DCB 62 uses (Silver Blades' refresh key), 0xC01E 7 (*files*).
- **The banks:** the scripts name cells from 0x4BC3 up as Champions' (0x4BC3/4 the map, 0x4BE6-0x4BE9, 0x4BF2, 0x4BFB,
  0x4C00 on) (*files*: `ecl_stats.txt`); the Player's lab places the script bank at DS:0x8C2D (base 0x4B00) (*Player*).
- **Built (Combat 210), seen in DOSBox** (lab combat208/dlab on :90 with the shipped slot A in its save folder,
  BEGIN ADVENTURING; frames combat210/cap n4.png-n7.png): **the start script is ECL1 block 16** (BEGIN ADVENTURING from
  a save whose block cell is 0: the opening, A YEAR HAS PASSED SINCE MYRTANI WAS DEFEATED ...; game.json new_game, the
  square 7,13 N as the shipped .PTY and the Coach's slot B saved in that block). **WAIT_KEY (0x1D)**: the text stays,
  row 24 reads PRESS BUTTON OR ENTER TO CONTINUE lit, a key goes on (n5, n6: two texts). **YES_NO (0x22)**: row 24
  YES NO, YES lit (n7, DO YOU WISH TO REST?); YES the equal flag, NO the not-equal flag (Talonius' Pools EclYesNo, read
  only, the second look; ours: NO skips the rest to 0x8189, MAYA's eulogy, as the script's IF_NE). **CLEAR_TEXT_EXIT
  (0x23)** built from Pools' EclRedrawExit (the text box cleared, the view drawn again, the script ended): **not yet seen
  in DKK**. Ours' walking screen is still blank for DKK (item 8, the pictures), so these were checked by ours' state
  lines (combat210/README.md), not by a frame of ours.
- **Open** (to read in GAME.OVR or see in DOSBox): the other eight new opcodes (MENU_HORIZONTAL_BOX, JOURNAL_ENTRY,
  PLAY_SOUND, LOAD_FILES, ENCOUNTER_NOP, SHOP, FIND_NPC, REMOVE_MEMBER), SPRITE_START's fourth operand and TREASURE's
  list; whether the 0x00-0x41 opcodes keep Pool's meaning; **cells are bytes in DKK** (the save) where ours keeps
  words: an ADD past 255 wraps in the original (open: ours'); the character window's cells. The opening's fight
  (0x8621 LOAD_MON from MON1CHA's 216-byte records, then COMBAT) needs DKK's monster record: combat's next.

## 5. Rules

The books' rules (paladins, rangers' druid and mage spells, the higher levels, the undead and death knights, the free
temples, the copy-protection word to skip) are in `docs/krynn-plan.md` 1b and the Player's strategy notes; this file
adds none yet. Each is to come from GAME.OVR read in our lab and from DOSBox, as Champions' did.

- **TURN and the dragons at Kalaman's bazaar (Combat 224, lab combat224; the original from combat217's slot B, 5,6
  N 14:05, put in as B and today's B kept in origB/):** THE BAZAAR CENTER. WAIT HERE? NO: the question stays through a
  turn and Esc (f/n00-n40, ours pixel-equal but the QoL mini-map). YES, LISTEN, GIVE HIM THE SLEEPSTONE? NO: the blue
  dragons' fight (ECL1.32 0x89A8 LOAD_MON 2, 3, 2): **TURN is offered only while the fight has loaded an undead kind**
  (BAND AIDA f/e00 MOVE AIM USE CAST QUICK, BOO BEGONE e430 MOVE AIM USE CAST GUARD QUICK; with undead loaded TURN
  shows: combat220 m30, combat221 u31; Pools combat.pas CombatMenu with eclvm.pas LOAD MONSTER, as Champions'): the
  undead level is the record's 0x31 (MON1CHA: GHOUL 3 ... LICH 12; SKEL WARRIOR, DEATH KNIGHT and the dragons 0).
  Ours offered TURN in every fight: fixed (fight_menu turn_loads_at 0x31). **The dragons' places (Combat 225, lab combat225):** SPRITE_START's fourth operand is
  the set of ways the foes come from (bit 0 N, 1 E, 2 S, 3 W; kept to the next START): the bazaar's 0x899C START 2, 1,
  255, 11 gives N, E and W. Each foe takes the next way after the last (from N on: E, W, N), its team anchored the
  encounter distance that way (1 when it is 0 and the way isn't the party's facing), facing the party; the first line
  holds count / (2 x the ways), and a way's slot grid starts afresh each time the way changes (Talonius' Pools
  eclvm.pas EclSetupMonster, combatst.pas PlaceAllCreatures, read only). Ours (placement.gd place_spread, ecl.json
  hostile_directions): the dragons at 26,11 (N, on the party's square), 34,13 (E), 20,12 (W); from BAND AIDA at 26,13
  AIM gives 2, 6, 8 as the original's (combat225 ours/h1-h3 against combat224 f/e21-e23; the first view d40 equal but
  who acts). Before: the three in a row before the party. After the won fight THE PARTY HAS WON, A MOCKING LAUGH,
  VEXED ... VANISHES equal but the QoL mini-map (ours/d70-d90 against f/d70-d90), and EVIL ATTACKS' fight every cell
  equal but the lit member (initiative's dice; ours/da0 against f/da0). **AIM's view (Combat 226, lab combat226):** GAME.OVR 0x3C19F is DKK's BuildViewBuffer (the arena at DS:0xBD7A; the centre 3..46 / 3..21), Pools' own; NEXT / PREV first fly the aim from the last figure to the new one (AdvanceAimTarget's CombatAnimateMovingIcon, the flight's view rule: both ends in view, it stays; within 6, centred between them; farther, on the end), then DisplayMapViewCentered brings the view within 3 and sizes the box to the figure (Talonius' Pools cbtacts.pas, cbtmap.pas DrawCursorCell, read only). f/e22: N 26,11 to W 20,12 gives the midpoint 23,11, the view 20,8; e23: W to E 34,13 (14 apart) gives 31,10; a dragon has four boxes, one a square (e210, e220: the top-left's black right edge at x 30-31, the top-right's white left edge at 32-33). Ours had centred on W (17,9) with one box: fixed (fight_menu aim_flight, box_footprint); combat226 fix2/h0, h1 pixel-equal to e210, e220, h2 to e230 but the wall picture at 34,10 on the view's top row (the original's starts lower; the baseline's too: open). Pool's, Curse's and Silver's rebuilds animate the aim and size the box the same (code only; ours unchanged there). **The wall picture at 34,10 (Combat 227, lab combat227):** the arena's door corners as Pools' builder: the original's arena in memory at that fight (far DS:0xBD7A + 7, 50 a row; a cell's picture is DS:0x4423's first byte, the cell less 1) holds 1 (tile 0) at 34,10 and five more west-door corners where ours had 13, and 8 (tile 7) at 5,0 and 15,10 where ours had 1 (combat227 arena_orig.txt against arena_ours.txt; the other 1,242 cells equal); f/e230 draws tile 0 there pixel for pixel (its top 8 rows floor, its left column black). Talonius' Pools FillCornerNorthWest / FillCornerNorthEast the same, Pool's, Curse's and Silver's ours' (read only). Fixed (game.json arena_door_corners; Battlefield._door_corners): all 1,250 cells equal, h0-h2 pixel-equal to e210-e230 (combat227 ours2/).
- **Training (Combat 224, lab combat224; the original on :90 from slot E, Vingaard's hall at 11,5: ECL1.33 0x85D4
  'WELCOME. WILL YOU TRAIN?' YES, [7EA8] 127, PROGRAM 0; saved to F, the files compared with E's, then F put back):**
  the party menu is Pools' vertical one (column 9 from row 12, the lit line inverse, row 24 SELECT alone; f/t30) with
  KNIGHT CHANGE ORDER after TRAIN CHARACTER (Pools' change-class line; the change: the next bullet); TRAIN
  asks PICK CHARACTER SELECT (SELECT alone; t50, t62), then '<NAME> WILL BECOME: / A LEVEL n <CLASS>' (the name in its
  list colour, the class word from START.EXE 0xC58D: MAGE, FIGHTER, CLERIC) and DO YOU WISH TO TRAIN? with YES lit
  (t70). Five members trained (*save*, every byte of .GAM and .WIZ read): **AXEL GREASE** fighter 8 to 9: THAC0 byte
  0x1F 47 to 48, saves 0x2A-0x2E 10 11 12 12 13 to 8 9 10 9 11, HP 100 to 114 (rolled 0x6C +10, CON 18 +4);
  **BAND AIDA, BOO BEGONE** good clerics 8 to 9: .WIZ slots 0xBC 5 5 4 3 to 6 6 4 3 1, known flags 71 73 74 75 (the
  5th level's list), HP +9; **MOONSHINE, LUNA TICK** White mages 7 to 8: slots 0xD4 4 3 2 1 to 4 3 3 2, SPELLS TO
  CHOOSE (the robe's list less the known, levels with slots, the last lit: MINOR GLOBE OF INVULNERABILITY learnt, flag
  0x49 + 88), MOONSHINE's experience 413,952 cut to 399,999; every trained member's can-level-up byte 0xC6 1 to 0
  (still light magenta over the spell pick, th1). **The tables** (START.EXE's unpacked image): the level rows of 204
  bytes from 0x13320 (17 experience totals, then 17 x 8 slot gains), THAC0 19 levels a class from 0x12ED2, saves 18 x
  5 from 0x13BF4, the clerics' spells 8 levels of ten from 0x13EC4, the White and Red robes' from 0x13F14 and 0x13F64.
  **Ours** (game.json krynn_training, party_menu; krynn_training.gd writes the .WIZ's slots and the clerics' lists):
  the same keys give every frame equal (t30-tl1) but the HP's dice, and the saved F's .GAM and .WIZ byte-equal but HP
  (0x28, 0x6C, 0xD6). Not seen: past name level (Pools gives fixed hit points there), a knight's saves, a neutral
  god's row, the Red robe, the CONGRATULATIONS line (gone before a frame), the Esc in PICK CHARACTER (Pools: back).

## 6. Open, for the first DOSBox runs

1. ~~The .GAM and .WIZ against the live record~~: **done, section 2** (Combat 208: the four files are memory written
   out; Combat 209: the memorized list's cast bit and rest). Still open: each field past those the Player placed,
   .WIZ's zeros, SPECIAL and known bytes, the pointers' values in a file our engine writes.
2. ~~The .PTY blocks' sizes~~: **mapped, section 3** (Combat 208). Open: 0xA04-0xA07 and 0xA08's meaning.
3. ~~The two-line menu as DKK draws it~~: **seen, section 7** (Combat 208; Combat 209: SPEED, QUICK, the bandage's
   message). Still open there: YELL (no kender in any save; KENDER is on CREATE NEW CHARACTER's race list).
4. Each of the 11 new opcodes' behaviour, starting with WAIT_KEY, CLEAR_TEXT_EXIT and YES_NO.
5. The PIC and SPRIT blocks' header.

## 7. The combat menu as DKK draws it (seen, Combat 208)

Seen in DOSBox (lab `combat208/dlab`, frames in `dlab/cap`, README there): DKK 1.10, Sir Durfey's fight from the
Player's door save (`.lab/for-jeremy/deathknights-durfey`, slot F), all six members' turns over two rounds. Second look:
each member's menu in both rounds; the Up/Down rule and BANDAGE's condition also in the Pools rebuild's menu and combat
routines (*rebuild*, read only), which agree.

- **Training past name level (Combat 225; GAME.OVR 0x26E39, the hit points of a level; DOSBox on :90, slot E's
  members poked in memory in Vingaard's hall):** a class at or past its name level (START.EXE's image 0x12F84, DS:0x72A4,
  by the new level: cleric 10, druid 15, fighter 10, paladin 10, ranger 11, mage 12, thief 11, knight 10) gains a fixed 3
  (fighter, paladin, knight), 2 (cleric, ranger, thief) or 1 (mage) and no CON bonus; the fixed value replaces the sum
  of the classes before it (a multi-class: seen by Combat 226, next bullets); below it the best of two dice and CON as before. Seen: AXEL
  GREASE 9 to 10 and 10 to 11 +3 rolled and max (f/q4, u5), BAND AIDA 9 to 10 +2 (w3), MOONSHINE 11 to 12 +1 after the
  spell pick (x5), LUNA TICK 10 to 11 a die and CON (+2, max +4; y6). Ours (krynn_training name_levels_at, fixed_hp):
  AXEL and MOONSHINE trained the same in ours (oursT: rolled 71 / max 103, 24 / 38; THAC0 49, 43). The saves after a
  poked level: the original's own recompute set the table's values for the new level, ours moved the record's by the
  table's change (equal from a record whose saves fit its level, as Combat 224's AXEL 8 to 9); open whether DKK keeps
  a member's own offsets (Champions' KILDIRF did).
- **The recompute after training (Combat 226, lab combat226; GAME.OVR 0x36602; DOSBox on :90, slot E's members poked
  in memory in Vingaard's hall):** THAC0 is the best of the classes' rows (DS:0x71F2, 19 a class), **one better for god 3,
  or for god 6 and a mountain or hill dwarf** (BAND AIDA poked god 3, cleric 9 to 10: 47 where the row gives 46, f/u0);
  **the attacks** (record 0x57, half-attacks): fighter, paladin and knight above level 6 three, above 12 four, ranger
  above 7 three, never lowered (AXEL GREASE poked 12, trained to 13: 4, THAC0 52, +3 HP, f/r0); then the .WIZ slots
  (0x360F4), the saves (0x369F3, not read), the thief skills, the class mask 0x6B (the sum of DS:0x728A by class: mage 1,
  cleric 2, fighter 8, knight 16; record.json's names for 1 and 8 are swapped) and items the new mask can't use
  unreadied, the highest level. Ours (krynn_training thac0_plus, attack_levels) now the same (oursX, oursY); before: the
  rows alone and the attacks as loaded. **The saves are absolute** (two looks): MOONSHINE poked fighter 9 / mage 11
  (mage 7's saves) to 10 / 12 got [8,9,7,9,8], the lowest of the two rows; poked a mountain dwarf with saves 20 and
  trained to fighter 11 she got [12,8,7,8,8]: the rows' lowest but the first column 5 above it (a racial term, CON 18).
  Ours moves the record's saves by the rows' change, which equals the original's from any record the original wrote
  (the racial term rides along) and differs only on a poked record: no change. **Also seen, ours already equal:** SIR
  LOIN Rose 7 to 8 (XP 900,000 cut to 799,999, THAC0 47, HP +11: +7 rolled and CON +4; the Rose's 2nd-level cleric spells
  95-101 flagged, slots 2 to 2 1; the .WIZ byte-equal, oursS), and a multi-class past both name levels (MOONSHINE
  fighter 9 / mage 11 to 10 / 12: +1 HP after the spell pick, the fixed 3 then 1 replacing the sum, 1 / 2 raised to 1;
  the .WIZ byte-equal with 161 learnt, oursM). A mountain dwarf fighter / mage at mage 12 was offered the fighter alone.
- **The thief skills after training (Combat 227, lab combat227; GAME.OVR 0x36C31, called from 0x36602 only while the record's thief level 0x4B is above 0):** each of the eight skills (0x32-0x39) is worked out whole: the race's row (DS:0x7343, 8 a race by 0x20) plus the thief level's (DS:0x72AB, 8 a level), the first five DEX's too (DS:0x734E, 5 a point by 0x17); each row starts one byte in. DOSBox on :90 (slot E in Vingaard's hall, poked in memory): AXEL GREASE thief 4 and 700,000 XP, offered fighter 9 and thief 5 (f/z30), then 60 57 45 50 41 20 90 25 (recAXEL1.bin); BAND AIDA thief 8 and 900,000, cleric 9 and thief 9 (f/z50), 90 77 70 87 78 35 98 45 (recBAND1.bin): the formula both times. None of slot E's members has a thief level (their skills stay 0). Ours had kept the skills: fixed (KrynnTraining._thief_skills; game.json thief_race_at, thief_level_at, thief_dex_at): combat225's gameR poked the same (combat227 gameT, gameU), trained: the skills, the XP (500,000 and 499,999), THAC0 and saves equal; HP by the dice.
- **The class mask and the unready after training (Combat 227, lab combat227; GAME.OVR 0x36705, the recompute's next step):** the record's 0x6B is set again to the sum of DS:0x728A (by class: cleric 2, the second 32, fighter 8, paladin 64, ranger 128, mage 1, thief 4, knight 16) over the classes held; then each readied item (the record's 13 pointers at 0x81) that no held class may use (ITEMS' class flags) and isn't cursed (item 0x36) is unreadied (0x34 = 0). DOSBox on :90: AXEL with a poked thief level 8 to 12, BAND AIDA 2 to 6 (recAXEL1, recBAND1); AXEL's readied Plate Mail poked to type 51 (mage only) and trained fighter 9 to 10, thief 5 to 6: ready 1 to 0, the other three kept (and the skills 65 62 50 57 47 20 92 30, the formula's). Ours had kept the mask and readied items: fixed (KrynnTraining._class_mask; game.json class_bits_at): combat227 gameT / gameU 12 and 6, gameV the Plate Mail unreadied, the rest kept.
- **The character window's writes (Combat 226, code):** DKK's write routine (GAME.OVR 0x7642, the address less 0x7C00)
  takes only 0 (the blank-name flag DS:0xDB61), 0x1B-0x64 (the .WIZ byte at off - 0x1B), 0xB8 (record 0x3E), 0xC3-0xC8
  (the coin words at record 0x3F, 0x41, 0x43), 0x100 (1: okay and in play, record 0xC7 0 / 0xC8 1), 0x10C (0 / 0x80 /
  0x81 into 0xC9-0xCA), 0x119 (HP, 0xD6) and 0x312 (a call); any other offset is dropped. Every ECL1-3 block scanned
  (lab combat223/tools, raw operands): the scripts write the window only at 0x1B + n (ECL1.36's spent cast) and 0xC3
  (ECL1.35 0x80E8, the store-money path: 0 into the steel word); ours does both as the original, so its Pool-book path
  for 0x20-0x70 (party_member.gd set_record_byte) is never reached in DKK: no change. Reads: ECL3.99 0x1AB2 copies
  0xA5 + n, which DKK's read routine (0x72E2) takes from record 0x32 + n (the thief skills; 0 in every non-thief of the
  saves); ours reads the same bytes (party_member.gd thief_skill under the record map): equal.
- **A neutral god's and a Red robe's training (Combat 225, DOSBox as above, slot E reloaded):** BOO BEGONE poked to god 5
  (neutral) with 500,000 XP, 8 to 9: slots 5 5 4 3 to 7 6 4 3 1 (the good clerics 6 6 4 3 1), spells 144 146 147 148
  known; LUNA TICK poked to robe 2 (Red), 7 to 8 at 355,759: the experience cut to 349,999 (the Red row's level 9 less
  one), slots 4 3 2 1 to 4 3 3 2, the Red list (BLINK, HASTE ... FIRE SHIELD; f/zl1), 158 learnt. **Ours already the
  same**: both .WIZ byte-equal, the page and the list pixel-equal (combat225 oursN against wizBOO1.bin, wizLUNA1.bin,
  f/zk1, zl1), only BOO's HP dice apart.
- **KNIGHT CHANGE ORDER (Combat 225, lab combat225; GAME.OVR 0x19EA8 the petition, 0x19DA5 the change; DOSBox on :90
  from slot E in Vingaard's hall, SIR LOIN's record poked in memory, f/b05-p20):** nothing for a member with no knight
  level (0x4C) or a Rose (order 0x22 = 3; combat224 f/k3); else a page: the name centred on row 3, IS PETITIONING TO
  BECOME A (7, 5), KNIGHT OF THE SWORD / ROSE (10, 7), and on row 9 <NAME> IS TOO INEXPERIENCE (the data's 20
  characters; knight level under 3 / 4 or the experience under the Sword's 12,000 / the Rose's 27,000: their rows'
  totals at that level), <NAME> DOES NOT QUALIFY. (an ability, the first byte of each pair from 0x10, under DS:0x5A4's
  12 9 13 9 10 3 / 0x5AA's 15 10 13 12 15 3), or <NAME> MAY BECOME A / KNIGHT OF THE <ORDER> (row 11); row 24 CHANGE
  EXIT in every case. **CHANGE checks nothing again** (f/e01: DOES NOT QUALIFY, CHANGE, order 1 to 2: an original bug,
  docs/original-bugs.md D1): the order one up; experience under the new order's total for the knight's level drops a
  level: rolled HP - rolled / (level + 1) (2 past 9), max HP - that - CON's bonus (none past 9), HP no more than the
  max, THAC0, saves (the knight's rows: they move) and the highest level for the new level, the can-level-up byte again
  (f/h02: 7 at 150,000 to Sword 6, rolled 66 to 58, max 94 to 82, THAC0 46 to 45, saves 10 11 12 12 13 to 11 12 13 13
  14, highest 6; with 407,990 only the order). EXIT or Esc: nothing (k20). Ours (scripts/ui/knight_order.gd, game.json
  party_menu knight_order): every page pixel-equal (oursA-D k20 against b05, e01, n01) and the saved .GAM's bytes as the
  original's memory after CHANGE (A: order 2, 0xC6 1; B: as h02); ORIGINAL'S BUGS off: EXIT alone for one who doesn't
  qualify (oursE).
- **Two rows, 23 and 24, both from column 0.** Row 23: the words before the `@`; row 24: the rest. The query is empty.
  MOONSHINE (mage): `MOVE AIM USE CAST GUARD QUICK` / `DELAY VIEW SPEED END` (e3.png). Words are spaced by one blank.
- **Colours:** each word's capital letter (its hotkey) **white**, the rest of the word **green** (the string's lower
  case); the lit word is drawn **black on a white block**. The same in every menu seen: the start menu's row 24
  (`LOAD FROM WHERE? DEATH CHAMPIONS EXIT`, the query magenta), the walking menu (`MOVE AREA CAST VIEW ENCAMP SEARCH
  LOOK`, one row), AIM. The fonts are all capitals: the string's case shows only as colour.
- **Which words show** (each member, both rounds; montage5.png): MOVE, AIM, USE, GUARD, QUICK, DELAY, VIEW, SPEED, END
  always here; **CAST** for every caster (the knight SIR LOIN too), not the fighter AXEL (`MOVE AIM USE GUARD QUICK`);
  **TURN** for the clerics BOO and BAND, after CAST (`MOVE AIM USE CAST TURN GUARD QUICK`), not the knight; **BANDAGE**
  on row 24 after DELAY **while any party member is dying** (MOONSHINE's status 0xC7 poked to 5:
  `DELAY BANDAGE VIEW SPEED END`, bd1b.png). Not seen: YELL (no kender in this save). Pools' rule for the rest
  (*rebuild*): CAST when the member has a spell and may cast (not in an anti-magic zone), TURN for a cleric or a paladin
  above level 2 while under the turn limit, GUARD unless the member holds only a missile weapon.
- **The lit word at each turn's start: the first, MOVE** (every member; also after AIM's EXIT).
- **Left / Right** step through the words in order **across both rows** (QUICK -> DELAY), wrapping at both ends
  (END -> MOVE). **Up and Down both swap rows by position**: a word's place on row 23 plus row 23's count, clamped to
  the last word; back by the same, clamped to row 23's last (DELAY <-> MOVE, USE <-> SPEED, CAST <-> END, GUARD -> END,
  END -> CAST; montage2.png, montage3.png). Home and End do nothing.
- **A hotkey acts at once**, from either row, whatever is lit: G ended MOONSHINE's turn on guard; B with LUNA TICK lit
  on MOVE bandaged MOONSHINE (status 5 -> 4) and ended LUNA's turn; the next member's menu had no BANDAGE.
- **MOVE:** row 23 cleared; row 24 `MOVE/ATTACK, MOVE LEFT = 12` (magenta) with **DONE** lit straight after the number,
  no blank (e4.png). Enter there with no step taken goes back to the menu.
- **AIM:** row 23 `RANGE = 0` (green); row 24 `AIM:` (magenta) then `NEXT PREV MANUAL CENTER EXIT`, **PREV lit at the
  start** (twice: opened from MOVE lit and from CAST lit; aim2b.png, montage6.png). TARGET wasn't offered (START.EXE's
  string has `Next Prev Manual Target Center Exit`).
- **BANDAGE's message** (Combat 209, slot J, the Nightmares fight after Soth's dream; LUNA TICK poked to 5 on BOO's
  turn, B; lab combat208/dlab cap/b9c g0.png and g1.png, 0.2 s apart, the same): under the bandager's panel (name, HP,
  AC, weapon), after one blank line, the patient's name in the name colour (magenta) and on the next line
  ` IS BANDAGED` (green, one leading blank); rows 23-24 empty while it shows; the patient's status 5 -> 4; then the
  next member's turn. At game speed 0 it was gone before the first grab (cap/b9b); seen at speed 9. BANDAGE shows only
  on a menu drawn while a member is dying (a status poked under a drawn menu shows no BANDAGE until the menu is drawn
  again).
- **SPEED** (cap/sp1.png, sp2.png, sp4.png, spm.png): row 24 only, `GAME SPEED: (n)` (magenta) then the words
  `FASTER SLOWER EXIT`, **FASTER left out at 0 and SLOWER at 9**; S raises n by one (0, 1, 2, then held at 9); the save
  had 0. The lit word: SLOWER at (0), FASTER at (1), EXIT at (9) (the light's rule: open). EXIT goes back to the
  member's menu, his turn still on.
- **QUICK** (cap/q9 m.png): no screen of its own: Q hands the member to the computer at once (SIR LOIN at once
  `SIR LOIN / ATTACKS / NIGHTMARE / AND MISSES` under his panel, rows 23-24 empty), and he stays so: no menu for him in
  rounds 2 and 3 (the second look) while every other member got one. How it is undone: open.

**For ours** (when Jeremy or the Lead says build): the menu routine needs the `@` row break, a capital-letter hotkey per
word drawn in the hotkey colour, Up/Down by position as above, words registered per member (BANDAGE, TURN, CAST,
GUARD, YELL), and the hotkey acting without lighting first. The walking, camp and shop menus use the same routine on
one row.
