# Curse of the Azure Bonds: what changed from Pool of Radiance

Main's queue item (Methods 10, 2026-11-28 12:44; the board's Queues, "From 2 Dec" (2)): Talonius' Pool and Curse
rebuilds compared routine by routine (`~/gbr/refs/talonius/`, the v1.3 tags; **read only, copy nothing**: no code, no
tables, our own words; every rule checked in DOSBox before ours relies on it, CLAUDE.md). This file is Curse's queue and
coverage checklist: each routine read gets its line under "Read" (what Curse does differently and what ours must change,
or "as Pool"), and the checklist below shrinks as it goes.

## Ours for Curse (main chat 171, 2026-11-30: the engine changes by area, main path first)

Drawn from every unit's "Ours:" line below (176 of them), for Jeremy and the Lead to plan 2 Dec's work. Each item
names the units whose lines give the detail. "Per game" means a table or branch keyed by the game, Pool's kept as is.

1. **Load and run Curse's scripts at all** (eclvm, eclmenu, menucore, saveload; nothing plays before these):
   the game as a setting everywhere; the script memory's named cells and banks moved (0x49xx -> 0x4Bxx, 0x6Dxx ->
   0x7Exx; the script at 0x8000) as a table per game in `ecl_vm.gd` and `main.gd`; **CLOCK decoded with two
   operands** (one desyncs every script after it); DUMP removing any member, DESTROY ITEMS working each record out,
   0x3C (the copy-protection question: a design question), PROGRAM 8 and 3, RETURN through EXIT, CLEAR BOX, CALL's
   keys, DIVIDE's write, DAMAGE's bit, ROB's third operand, CHECK PARTY's keys and layout, the new character reads;
   the previous-script cell 0x4BF2; the start, load and new-game paths (speed 4, the start room).
   **Main chat 181, done:** the game is a setting (`GameData.game_id()`: `--game=`, `GBR_GAME`, settings [game] id;
   `content/<game>/game.json`); the script memory moves Curse's banks into the engine's (Pool's) layout as operands
   decode (`content/curse/ecl.json`: the banks, CLOCK's two operands, the CALL keys 0x2E10 and 0xB200, DIVIDE's
   remainder 0x7F3F), so every cell ours names keeps its name; the new game's start (ECL2 block 1, 7,13 east). Curse's
   start runs in ours (texts, pictures, walls, walking, the innkeeper); **checks 676, 677** (Tilverton's streets): MATCH;
   the PRESS prompt's wording per game (seen).
   **Main chat 182, done:** Curse's script-engine rules as a table (`content/curse/ecl.json` "rules", `EclScript.rule()`;
   none for Pool): the refresh 0x2E10 reads the wall ahead again (**seen**, check 678: the bar's LEAVE at 5,10 E, 0xC04E
   2), RETURN with no GOSUB through EXIT, DAMAGE's 0x10 hurting on a made save, ROB's third operand as the item chance
   (check 682 runs the sage's ROB 1, 50, 0; its two heavy items aren't a test of it), LOAD_CHAR's one-shot not-found
   (the 0x100 read); DUMP (any member; the one before made current) and DESTROY ITEMS (each record worked out again):
   both only in Curse's scripts. The previous-script cell 0x4BF2 behaves as Pool's 0x49F2 (the same writes at NEW_ECL
   and after the init; the load checks pass through Tilverton's init test). **Curse never calls 0xC018** (only 0x2E10,
   0x6803, 0xB200, 0xC01E: every block disassembled), so its test is moot. **Ours' new game put Pool's wall-slot values
   into Curse's script cells 0x4CFA-0x4CFF** (0x4CFE holds ECL2 block 4's flags): fixed (seen in no check: the checks
   load saves). Checks 678-683.
   Open: PROGRAM 8 (the ending, ECL6 block 67) and 3 (the demo only, ECL1 block 82); CLEAR BOX's redraw (display;
   before NEW_ECL 80 and after a fight); CALL 0x6803 (the opening story's animation, ECL1 block 82, display); 0x3C (the
   copy-protection question, ECL1 block 80: a design question); CHECK PARTY (its one use writes nothing in the original,
   as ours: no change); speed 4.
2. **Saves and the party** (saveload, chargen): Curse's save tail and character files (`CHRDAT<x><n>.SAV`, items in
   `.SWG`); **the Pool import** (300 platinum, no items, level and XP kept; the Strength slip fixed by default,
   original-bugs C2), checked from a made-to-order Pool save; new characters at level 5 (25,000 XP for a magic-user,
   300 platinum, its spells), the party menu's import and refusals, MODIFY, hit points and rolls per game.
   **Main chat 181, done:** Curse's saves load (`RecordMap`: the 422-byte record moved into Pool's layout,
   `content/curse/record.json`; .SWG items, .FX effects; the names at 0x3215; the 3D view from 0x4BE6); Curse's
   racial effects (no 90). **Main chat 182, done:** saving in Curse's format (ours' camp SAVE: `OriginalSave` with
   `content/curse/game.json` "save": 0x335D bytes, the wall sets as (set, slot) words at 0x3208, the states at 0x3206,
   the count at 0x3214; the 422-byte records written as the engine's fields over the record as loaded, kept through the
   quick save; .SWG, .FX). **Seen:** ours' save of the lab's Tilverton save equals the original's up to the names; the
   original loads ours' save, walks and saves byte for byte as from its own (lab `data/c182/sv1`); check 683 (ENCAMP
   SAVE, a files list). Curse's spell slots 1-3 now load (they didn't: casters had none in ours). **The Pool import's
   converter** (`PoolImport`, `content/curse/import.json`): on Player 89's DOSBox import of party A the six records
   ours imports, works out and writes are the original's but for its own work at load (the poison save, C4; the thief
   skills by race; 0xF2, 0x189) and pointer bytes (lab `data/c182/imp`). **Main chat 183, done:** the party menu's ADD for Curse (`content/curse/game.json` "party_add"): ADD FROM WHERE? CURSE
   POOL HILLSFAR EXIT; each source's files in the save folder (.GUY 422; .CHA and saved games' .SAV 285, "FROM SAVED GAME
   <x>"; .HIL 188), sorted per kind, NPCs and members left out; POOL calls `PoolImport.member()`; the three refusals
   (green, game speed x 100 ms; the paladin's twice) and the limits (six player characters, eight in all; the list
   closes then); the highlighted word and list line in inverse (`GameScreen.inverse_highlight()`, game.json "menus").
   **Seen** (lab `data/c183/add`): ours' ADD FROM WHERE? and POOL's list equal the original's cell for cell but the
   frame. **The load-time work** (`PoolImport.load_time`, import.json "load_time"; Talonius' Curse LoadChar and
   RecalcClassStats, read only): a thief's skills from Curse's own tables (12 levels; `ClassTables` reads the thief
   tables apart from the others) plus the race's and dexterity's changes **plus 7** (RecalcThiefSkills adds a local it
   never sets; the stack byte there is RecalcSaves' last loop value, 7: seen, DURGIN all eight skills +7); the poison
   save with the dwarf's and halfling's Constitution change added with ORIGINAL'S BUGS on (C4); the files beside an
   import found by the character's name (`file_stem`: <NAME>.SWG, .FX, .SPC), so a saved game's member gets no racial
   effects without a <NAME>.SPC. On Player 89's import (bugs on) ours' six records equal the original's but for two
   heap pointers (+0xF2, +0x189) it never reads back. **Main chat 184, done: REMOVE writes <NAME>.GUY**
   (`content/curse/game.json` "char_file"; `OriginalSave.write_char_file`, `PartyMenu._to_file`): a player character's
   record with .SWG and .FX under the name made a file name; an existing file asks "OVERWRITE <NAME>? " (yellow) YES
   NO, NO lit, NO asks "NEW FILE NAME: " (green; 8 letters, white from column 16; Enter or Esc ends, empty asks again)
   and asks again while that one exists; an NPC gets DROP instead; ADD, CURSE lists only the .GUY files (no roster); a
   new character goes to its file too; a game's save, its load and DROP delete each member's <NAME> files; a .GUY's
   member worked out again as it joins. **Seen** (lab `data/c184/guy`, `ck10`): the prompts' row 24 equal DOSBox's cell
   for cell; check 687 MATCH (ours' MAT2.GUY and the saved records equal the original's but heap pointers). Open: the
   creator's "SAVE <NAME>?" question (main chat 188: done), DROP's three lines (docs/known-differences.md); the
   Hillsfar import; memorized slots past 21, spell slots 4-5.
3. **The character record and rules** (charhlp, classcal, fxengine, effhndlr, magic): **main chat 184: the spell table
   per game** (Combat Chat 90's reading: 100 names and 100 entries in Curse's START.EXE; the class byte mapped:
   game.json "spell_table"); memorised slots 84 (Pool 21),
   spell slots to fifth level with paladin, ranger and the slot items; caster level (druid list, ranger, the old
   levels); **changing class** (dual class: when the old class counts, unreadying and READY refused until the new
   level passes the old (seen), turn undead, the sweep); saves and
   thief skills per game; racial bonuses read from flags; the dwarf's and halfling's Constitution change on poison saves
   (seen in two records and two fights: it makes the save worse; original-bugs C4, fixed by default); the effect numbers
   and trigger lists as content tables; a recast replaces a timed copy even when shorter (seen); a score's effect ending works the score out again; who may read which scroll
   (the paladin's OOPS!, seen).
4. **Menus and keys** (menucore, camp, viewchar, gametime): **Enter runs the highlighted item; the highlight in
   inverse** (both seen); **an arrow at the fight menu goes into MOVE with that step** (seen); list paging's reset; Curse's discarded keys; the camp with FIX on and its own rules (all
   cures, members not okay skipped; its rest time seen, the budget 14 + 27 a cleric, pinned with two parties); a
   resumed REST works the study hours
   out again (seen; ours already does); the rest menu's words and keys (D, A, S; minutes first), the memorise countdown
   without Pool's wrap; VIEW's bar per game with lay on hands and cure disease; spell lists' titles. **Main chat 185,
   done:** the spell lists' titles (game.json "words", `GameData.word`: IN GRIMOIRE, TO MEMORIZE seen; TO SCRIBE, TO
   CHOOSE from the rebuild), the memorize list's frame (no rope under the title), its lit line in inverse, and the
   shared highlight back on the first word as ENCAMP, CAST, VIEW, the camp's VIEW/MAGIC/REST/ALTER and MAGIC's
   CAST/MEMORIZE open (game.json menus.first_word_on_open, `EclVM.menu_first`; camp on SAVE, MAGIC on CAST seen):
   LEDERA's (fighter/magic-user) and SHARA's (cleric, both pages) camp MEMORIZE equal DOSBox cell for cell (lab
   data/c185/mag). **Main chat 211, seen** (lab data/c211/ck217-ck219): the camp's CAST list (LEDERA, SHARA; spells
   poked at +0x1E) and SCRIBE's list (FAELAR's two MU scrolls, a level heading at every change of level) equal DOSBox
   cell for cell, each opening on its last spell (MenuVertical's index -1 wraps to the list's end). **Differences (a
   ready edit to Combat, `ck217/curse_display_spells.diff`):** DISPLAY is a vertical menu with no title (rows 4-22: a
   lit blank first, names never lit, Home / End wrap; camp.pas CampDisplayMenu); the VIEW sheet's SPELLS page lights
   its last spell and EXIT in inverse; the lists ignore Up / Down (Home / End only; Pool's the same).
   **Main chat 188, done:** VIEW's menu without the "VIEW:" title (menus.view_title) and the ITEMS list's lit line in
   inverse (columns 2 to the name's end): the camp's VIEW, ITEMS and End equal DOSBox cell for cell (lab data/c188/hl).
   **Main chat 189, done:** the treasure's LOOT list (game.json "loot": no title, 22 lines from row 1, the lit line
  inverse) and THE PARTY HAS WON's PRESS line inverse, equal DOSBox after Tilverton's patrol (monkeys by fx/mkmon.py,
  five slings; lab data/c189/tr_*.png against loot/u*.png, `probe_loot.gd`); and the shop's BUY list (game.json
  "shop": no SHOP title, 22 lines from row 1, the first item lit at every BUY, the lit line inverse from the name to the
  price's end) equals DOSBox cell for cell at the Weaponers of Cormyr (lab data/c189/shop).
5. **Text timing** (textrend, blit): the per-character typing time per game; the timed pause's factor 0.100; a page
   key drops the keys typed ahead; keys typed during a load dropped; the text's background colour.
6. **Towns: shops, temples, treasure** (shop, temple, money, postcbt): the price scale cell (x 4, x 2, half; scale 16's
   15 fixed by default, original-bugs C1; both seen); the temple's HEAL at 5,000, sixth in the list, to the maximum
   less 1d4 even below the member's HP (seen; fixed by default, original-bugs C3); Curse's treasure tables, random items'
   plus and scrolls; monsters' items to the pile with no roll and no cap (seen); the prime-requisite +10%; the NPC's cut per game;
   **SHARE's remainder: one more coin to a member while one fits** (seen at the load limit; Pool: only when the whole
   remainder fits). **Main chat 185, done:** the temple's and shop's screen shows the portrait the script's last
   PICTURE set (Curse runs PICTURE, the flag and COMBAT in one go: ours had kept the old 3D view; both games' rule) and
   Curse's place line on row 15 (game.json shop_place_line): the Temple of Gond equals DOSBox cell for cell; the shop
   too (main chat 218: Tilverton's Weaponers and Hap's store, the menu and BUY's pages cell for cell).
7. **The overland map and the 3D view** (menucore, eclmenu, view3d, explore, charhlp): the overland mode (picture,
   map view, cursor blink, tables as content), the 3D-view flag 0x4BE6 switching screens; the backdrop by facing and
   hour; no figure off the 3D view; no bump on a refused step, the step's pause; the locked door with Knock; frames,
   portraits, the 8x8 symbols and sounds per game. **Main chat 184, done: Curse's frames** (`content/curse/game.json`
   "frame"; `GameScreen._frame_tile`; Talonius' Curse border.pas and sym8x8.pas, read only): every frame cell ours
   draws with Pool's three tiles takes Curse's glyph for its place from START.EXE's tables (DS 0x0B50, 306 bytes: the
   edges, the rules, the view's inner box, the combat frame's columns), block 202's frames from 30 (the inner box from
   20); colour 13 clear; in combat the glyphs' black and dark grey change places. **Seen:** the walking screen's 225
   frame cells, the temple's menu and list, the party menu, the combat frame's 143 cells (three fights' shots) equal
   DOSBox's (lab `data/c184/tmp1`, `probe_cframe.gd`). The temple's list has no rule under the greeting in Curse
   (game.json "temple" "title_rule").
   **Main chat 190, a first DOSBox look at the overland** (the Player's `p2start/p113v3_voonlar_full` as slot B; lab
   `data/c190/ov` o1-o4): the overland picture fills the view's top (rows 1-15, the whole width, no party list or
   place line), a white square on the party's place (Voonlar; its blink not timed yet); the message window below (rows
   17-22) "YOU ARE AT THE EDGE OF VOONLAR. WILL YOU ENTER OR CONTINUE YOUR JOURNEY?", the menu ENTER CITY JOURNEY ON
   CAMP SEARCH AREA; JOURNEY ON lists "FROM HERE YOU MAY JOURNEY TO" SHADOWDALE TESHWAVE YULASH in the window (the
   first lit, inverse); a pick asks "HOW WILL YOU GET TO SHADOWDALE?" TRAIL WILDERNESS EXIT (EXIT back to the edge's
   menu). The menus are ECL1's; the build plan is on the board (main chat 190).
   **Main chat 191, the look finished** (lab `data/c191/ov`: `blink.py` polls the cursor's cell every ~7 ms, `film.py`
   saves every changed screen): **the cursor** is a solid white 8x8 cell (all 64 pixels 255,255,255) on the party's
   place, Voonlar at cell (20, 4) (pixels 160-167, 32-39), Shadowdale at (12, 8); hidden, the picture under it shows
   again. **Its blink, timed twice:** after JOURNEY ON's list came up the cell was hidden, shown at 0.25-0.30 s, hidden
   at 0.76 s, then shown 0.50 s / hidden 0.26-0.33 s for as long as the menu waits (the edge's horizontal menu and
   JOURNEY ON's vertical list alike): the code's 0.30 / 0.80 then 0.50 / 0.30 (menucore). **A journey (TRAIL to
   Shadowdale, no encounter this time):** no walk along the road; the message window is overwritten (not cleared
   first) with "YOU ARE AT THE EDGE OF SHADOWDALE. WILL YOU ENTER OR CONTINUE YOUR JOURNEY?" typed out, the menu ENTER
   CITY JOURNEY ON CAMP SEARCH AREA drawn, then the cursor at the new place 0.3 s later (`t_001`-`t_005`). **ENTER
   CITY** (`e_001`): the walking screen's layout comes back at once: the village picture in the 3D view's box, the party
   list, the place line "S 03:49" (facing and time, no coordinates), "YOU ARE IN SHADOWDALE. WHAT PLACE WILL YOU VISIT?"
   and INN STORE HALL TEMPLE BAR LEAVE. **LEAVE** (`l_001`-`l_016`) goes back to the overland picture and the edge's
   text and menu. **The code (Talonius' Curse, read only):** a load with 0x4BE6 = 0 loads the overland picture
   (saveload LoadGame), the game loop sets the overland state, keeps the saved script image and runs its init entry
   (eclvm GameLoop); the walking menu does nothing in the overland state (explore MapMainMenu), so every menu on the map
   is the script's.
   **Main chat 191, built (steps 2-4 of the plan; checks 704, 705):** (2) **the load**: ECL1's init is the whole
   overland (it falls into the edge's loop at 0x814B and waits at its menus), so an overland load keeps that wait
   (ours had ended the init and shown the walking menu: E opened ours' camp, not ENTER CITY); the save on the map keeps
   the square byte and the wall sets it loaded. (3) **the screen** (`scripts/game/curse_overland.gd`, game.json
   "overland", `GameScreen.overland_top`): BIGPIC1 block 121 (304x120) at cell (1, 1) in the window frame with the rule
   across row 16; the cursor's tables at START.EXE DS 0x0A4A (columns) and 0x0A6A (rows), 32 places (5 Voonlar at
   20,4; 1 Shadowdale at 12,8: seen); its blink from menucore; no automap and no area script off the 3D view. A
   script's vertical list lights its line inverse (DOSBox: SHADOWDALE black on white, the text's width). **Cell for
   cell against DOSBox:** the edge's screen, JOURNEY ON's list and Voonlar's village screen equal ours but for the
   cursor's blink phase. (4) **0x4BE6** (part): the screen follows the cell at every redraw; WriteGbvm's interface
   state (`EclVM.ifc_state`, `prev_ifc`) gives an overland camp save's 0x3206. **A journey after a load (705)** found
   three more rules: the load's flag stands through every NEW_ECL from the overland's init (the per-visit cells
   0x4C00-0x4C1F and 0x7F79-0x7F82 kept: the journey's hours 0x4C06 = 6); a block loads into a cleared script bank
   (ecl.json `script_bank_cleared`); after an overland load no map is in memory (a NEW_ECL's square byte reads 0).
   **Main chat 192, built (steps 4 and 5; checks 707, 708; lab check 706 unsealed):** **a fight from the map**
   (DOSBox, p113v3's Voonlar, dice 11111111, JOURNEY ON YULASH TRAIL: the Zhentil patrol): the text over the overland
   picture, "A BATTLE BEGINS..." on row 24 with the picture still up and the text box cleared, then the arena: Curse's
   wilderness field (`scripts/game/curse_wild.gd`; combatst.pas BuildWildernessArena, read only; START.EXE DS 0x0354
   the class byte by the place number in 0x4CA1, DS 0x26A8 the 65 terrains: cost, clearance, blocking, picture):
   grass; a river (class 0x20: 35%, 0x10: 75%) from column 34 - 5d4 down to the right with d20 fords; trees (10%
   +/- by class, a second roll for the one-cell kind); the ground's features by a weight's five odds. The first menu's
   screen equals DOSBox's cell for cell (`ov/f_007`, ours with --anim) but the rope's knots (Combat's, board). The
   view opens on figure 1 as placed on the fight's own field. After the fight: THE PARTY HAS WON, the treasure, the
   overland picture drawn again and the edge's text and menu (equal but the fight's HP). **The fight itself differs**
   (check 706: HP, arrows, the clock): terrain step costs (2 and 4 outdoors) aren't in ours' combat (Combat's,
   board). **Enter at a script menu:** Curse's MENU_HORIZONTAL of several words takes Enter as its lit word (DOSBox
   three times; the rebuild reads otherwise: the GOG game's rule kept; game.json menus.enter_takes_lit). **0x4BE6
   held:** a script's write to it keeps the screen until CLEAR_BOX, PICTURE, NEW_ECL or COMBAT (DOSBox: "YOU ENTER
   THE PIT." over the overland picture; EclVM.view_held). **Into a 3D area and back:** Yulash's ENTER CITY is "TOO
   HEAVY" after the Pit's start (0x4C5B); SEARCH AREA enters the Pit (NEW_ECL 17; check 707), its back door facing W
   leads out to the map ("AS YOU DEPART, A HUGE FORCE OF ZHENTIL KEEP TROOPS INVADES THE CITY FROM THE NORTH.":
   check 708); both saves equal the original's byte for byte. **(5) CLEAR BOX** (EclClearBox): the frame, the list and
   the place line redrawn, the view black inside its frame until an op redraws the view or the script stops (DOSBox,
   Yulash's first entry, 0x4C5B and 0x4C40 poked in a lab save: SNEAK IN's horse pages). **The backdrop** (view3d
   DrawBackdrop): SKY.DAX 250-252, the horizon picture (the cobbled ground) always, the sun and north sky under an
   open light-cyan sky (DOSBox, Yulash facing W and E at 04:01: equal cell for cell but ours' automap). **Escape at
   JOURNEY ON's list** takes the lit place (VOONLAR), as ours: seen, no change.
   **No figure off the 3D view:** every SPRITE_START on the map (ECL1 blocks 80-82) runs straight into COMBAT; the
   "A BATTLE BEGINS..." screen equals DOSBox's (the overland picture up, the box cleared, no figure). **ENCOUNTER
   MENU** is not used by the overland's blocks (80-82): nothing to draw outdoors.
   **Main chat 193, built (checks 709-711; lab check 706 still unsealed):** **a menu encounter on the map:** the
   journeys' encounter table (ECL1 block 81 at 0x9D09, by 0x4C9D = place x 4 + choice) gives encounter 9 on Voonlar
   to Teshwave (21); by WILDERNESS (0x4C9E = 1) it reaches "A GREEN ROBED GROUP FOLLOWS YOU. WHAT DO YOU DO?" ATTACK
   TALK IGNORE (0x9921; needs 0x4C5B = 0 and 0x4C8D = 0; no dice), TALK: "THEY SAY THEY ARE FOLLOWING THE 'CHOSEN
   ONES' TO YULASH.", Teshwave's edge (check 709; every screen equal DOSBox's but the party's square's blink phase:
   it blinks at the menu in both). In the journey list only Home and End move the lit line in the original (Up and
   Down do nothing; ours' Up and Down are P33's QoL). **Zhentil Keep from the map** (0x4C9B = 0x4C9C = 12, 0x4C5A = 0
   poked): ENTER CITY (0x8324) runs NEW_ECL 32: journal 32's questioning, the guard's line, "YOU JOIN THE TEEMING
   MASSES OF THE INNER CITY.", the 3D view at 2,0 S (check 710); turned round, a step N off the map leaves by ECL4
   32's on-move (0x7ED5, NEW_ECL 81) to Zhentil Keep's edge (check 711); saves equal byte for byte, screens equal but
   ours' automap (QoL). **The overland fight's terrain** (Combat's request, built by main on the Lead's note): a step
   costs the terrain's cost x 2 (x 3 diagonally); the player's dearer step is refused with CAN'T GO THERE in every
   Curse fight (Combat Chat 81); and the field's walk, sight and costs come from its own terrains (23, 32-65): terrains
   1-31 reuse the pictures with other rules, and ours had walked and seen through tree tops. Check 706 traced against
   the original's dice: equal for 3559 draws, then a fighter's arrow at FAELAR hits the original's rear AC (Curse's
   facing after a blow: section 8, Combat's).
   **Main chat 194, the coverage pass of the Player's route (checks 712-719; each from a Player save, the original's
   side from a fresh load with the dice, saves equal byte for byte, screens cell for cell but ours' automap):** 712
   the guild's last door into the sewers (ECL2.3), 713 the sewers into the Fire Knives' hideout (ECL2.4), 714 Hap from
   the map (ECL5.49), 715 Hap's gate back to the wilderness, 716 Yulash (ENTER, ASK PERMISSION, the horseman's 5
   damage, PARLAY, GO WITH GUARDS, the waiting room), 717 Myth Drannor (the thri-kreen's WAIT, PARLAY and the typed
   TYRANTHRAXUS), 718 Ashabenford's HALL and LEAVE. **Built, each a display difference seen in DOSBox:** the 3D view's
   sky colours are Curse's own table (START.EXE DS 0x0A8A: values 2 and 13 dark red and dark green; Pool's light ones
   before; game.json start_exe view); an area entered from another 3D area keeps the old view on screen while its init
   waits, until the init ends or calls the view redraw (the sewers' entry text over the guild's door; the hideout's
   init redraws first; only an entry from the map redraws once map and walls are in: eclvm, read only;
   arrival_view_after_init); an area's walls are the running script's LOAD_AREA_DECO (Hap and the Cave of the
   Dracolich share GEO5 map 50, ours drew the Cave's in Hap; deco_from_script); a figure reaching the party draws no
   picture while a picture is up under the same head (Yulash's guards' walk, ecl.json figure_same_head_not_redrawn)
   and never inside the encounter menu (encounter_figure_no_picture: Myth Drannor's thri-kreen stays a figure through
   WAIT, PARLAY and its question: eclmenu DisplayMonster, read only); the training hall's member list puts the shared
   highlight on the first word (the village menu after HALL comes back on INN: menucore MenuVertical, read only). The
   temple keeps the shared highlight as it opens and takes Enter for the lit word (719: Hillsfar's TEMPLE on APPRAISE;
   temple.pas, read only; game.json temple open_keeps_lit, menus enter_takes_lit). Curse's APPRAISE page: built since
   (money.pas AppraiseMenu: its own layout and gem roll; checks 720-722, 351f0064).
   Seen, no check: the Cave of the Dracolich from Hap's gate (YES, CAVES: "YOU HAVE ENTERED AN ANCIENT LAVA TUBE.")
   equal DOSBox's to the salamanders' fight, which starts at once (no camp before it; the fight's first screen: a
   look for Combat).
   **Main chat 195, Curse's APPRAISE (checks 720-722; Hillsfar's temple and STORE from the Player's
   p101d2_hillsfar_ready, the original's side from a fresh load with the dice; saves equal byte for byte, every frame
   equal):** a page of its own (money.pas AppraiseMenu, read only): the walking screen's inside cleared, its border
   kept; the member's name (row 1), "YOU HAVE A FINE COLLECTION OF:" (7), the gems (9) and the jewellery (10); row 24
   "APPRAISE :" in magenta and the menu string "  GEMS  JEWELRY EXIT" (a word only for what the member has; the lit
   word's light takes the extra space after it: MenuHorizontal's options); a piece's value on row 12 under the counts
   as they were, "YOU CAN :" SELL KEEP; the page drawn again after the choice. The value rolls are Pool's (the same
   dice: 500, 1368, 1000 in both). Every menu keeps the shared highlight (KEEP lights JEWELRY next; EXIT the temple's
   third word, POOL; Esc and the arrows leave it where it was: only a letter sets it). Enter takes the lit word (Pool's
   page ignores Enter); the extended keys are Pool's (Right sells, Left keeps; on the page they do nothing but Home);
   K at a SELL-only menu does nothing (Pool's sells). The shop keeps the shared highlight as it opens (Hillsfar's
   STORE opens on VIEW; shop.pas ShopMainMenu). game.json appraise.page, shop.open_keeps_lit.
   **Main chat 195, the coverage pass on:** the guild's treasure room (check 723: KNOCK at the wizard-locked door, the
   treasure's 3048 XP, TAKE ITEMS, the leave question, the room's rest text) and the Pit's first texts (724: ECL3.17,
   0,0 to 2,2) equal the original's. The Wizard's Tower (ECL5.51, from p97a1 at the lair's door; frames only: every
   choice on the roof ends in a fight): its init's PICTURE 51 ends a held arrival view (ours kept the ramp under "YOU
   HAVE COME OUT INTO THE COURTYARD"); the bonds fade (9D15 writes 1 to 0x4AFF, the game's 0x4CFF, ANIM_REQUEST, then
   PICTURE 55): while a horizontal menu waits, each pass sends a quarter of the picture's pixels of the tinted colours
   to light red, and the menu clears the cell as it returns (portrait.pas DisplayImageBuf, blit.pas RemapPic,
   menucore.pas, read only; DOSBox: about a pass each 0.13 s, the last stray pixels random). game.json anim_request.
   **Main chat 197, the coverage pass on (checks 725-732):** the Pit's Alias and Dragonbait (ADD_NPC in Curse loads the
   record and draws nothing: saveload.pas AddCreatureToParty, read only; game.json npc_add), PARLAY's one-space prompt
   (EclParlay; game.json parlay_col: Curse only until Pool's is seen), the stairs; the Shrine's way back to the cell;
   Myth Drannor's Tirsheya and the rakshasa (an encounter menu's and PARLAY's choice leave the box: EclEncounter); the
   temple's upper floor; Voonlar's BAR; the Standing Stones and Essembra (CLEAR_BOX redraws the roster on the current
   member: EclClearBox). **The printer per PRINT (both games):** textrend.pas DisplayMessageWindow prints each PRINT's
   string apart with the cursor carried: the skip of spaces at a wrap never takes a string's last character, a row
   filled to its end moves the cursor on (a PRINT_RETURN after it leaves a blank row), a closing quote ending a PRINT
   stays on its row (PrintWrap.lines with EclVM.seams_of; lab `seamscan.py`: 18 Curse texts and 3 Pool texts change).
   *Worth a DOSBox look:* Pool's PARLAY menu (column 1 by the code); a member with no gems at APPRAISE ("NO GEMS OR
   JEWELRY": every member of the Player's Hillsfar party carries both).
   **Main chat 198, the coverage pass on (checks 733-739):** Zhentil Keep's streets to Olive, her niche and Dimswart
   (733); the Shrine's cell to the hooded woman's door (734); the temple front's GO WITH THEM (735); the magistrate,
   the courthouse and the arena's bar (736: **NewEclDone redraws the view once the new block's init is done**, both
   games: eclvm.pas DisplayMapView, read only; ours kept the barkeeper); the temple's office and bedroom (737: **TAKE
   on a coins-only pile opens the coin list at once**, both games, postcbt.pas LootTakeMenu; **Curse's coin list is
   MenuVertical with SELECT**, money.pas TakeMoneyMenu, also the shop's and temple's TAKE: game.json coin_menu); the
   walk to 13,2 (738) and the library with SEARCH (739). **A PICTURE that loads drops keys typed ahead** (Curse only:
   portrait.pas LoadAnimation / LoadPortraitBufs, blit.pas LoadPic end with DiscardPendingKeys; seen twice: the Cave's
   corridor, the temple front's GO WITH THEM; game.json picture_drops_keys). Frames only: the woman, the Cave and
   Dexam's scene (chk9049: equal; the bond's fade makes the next roll the player's wait), the chapel (chk9050: the
   fight's first turn to Combat). **Fixed from ck94 (check 740):** the sheet's "* " marks (Curse's readied items lend no effect by Pool's power
   table: its 0x88 raises an ability, and an item's effect goes in the effect list itself: viewchar.pas
   ToggleItemEffect; landed as Combat's game.json curse_item_codes, b91dae1a, the same night); the shop menu takes Enter for its lit word (a letter takes
   at once: the "letter only lights" read was the NO GEMS line, ~100 ms); the sheet's coin menu from column 21
   (' Select'; game.json sheet_coin_col); the camp's box is empty after VIEW (both games: camp.pas
   prints THE PARTY MAKES CAMP... once before its loop; Pool's DOSBox too); Curse's camp menu has FIX of its own
   (gdconsts.pas campMenu), so its EXIT lights AREA after camp (game.json menus.camp_has_fix). **APPRAISE for a
   member without gems** (both games: money.pas AppraiseMenu's PrintBottomLine): filmed at 60 fps, row 24 "NO GEMS OR
   JEWELRY" in green for the speed's pause in place of the menu, the box untouched (shop and temple). **Pool's PARLAY
   moods menu** starts at column 1 as Curse's (DOSBox, 4:21's dead elf; poolrad game.json parlay_col). **The camp
   sheet's coin list** (DROP, TRADE) is SELECT EXIT with the lit coin inverse (lab ck94; TreasureScreen.coin_menu).
   **Main chat 199 (checks 741-745):** the camp menu shows FIX always (campMenu; ck94's frame). **A load draws the wall
   sets it had loaded** when the init loads none (saveload.pas LoadGame keeps the slots; ECL4.34's init returns before its
   LOAD_AREA_DECO when 0x49F2 is 34: ours drew the Shrine's walls in the Cave). **EclInflictDamage** sets the column to
   38 before each hit (a hit after a full row lands a row further: ours' box joined a full row with a newline, both
   games) and redraws the party list on curChar (DisplayParty: the LOAD_CHAR walk's last member lit; ecl.json
   damage_lights_current). **MenuHorizontal's menuChoice** is one global index, reset only past a menu's end: after
   the coin list's SELECT the treasure menu lights VIEW (postcbt.pas LootMenu). The script's vertical menus move by
   End and Home (Down does nothing: the elf's pouch). **EclPicture's 255** redraws the view only with eclGraphics or
   spriteShown set (a picture or a figure since the last redraw; Pool's the same): the glen's red web, RETREAT, keeps the
   web's view. **0xC04F** is read on a step (and after the on-move script); a square's script moving the party leaves
   it (check 744). A load whose init loads no walls: the running script's own LOAD_AREA_DECO for the map (the save's
   tail drops an id whose set has no block: 17, 18, 16 saves as 17, none, 16). The Cave, the kitchen, the storeroom
   and the glen's knights otherwise equal. **MenuVertical** sets menuChoice to 1 each time it runs: the item list's menu
   comes back with READY lit after any command (USE on an unreadied scroll: MUST BE READIED, then READY; film
   `data/c199/sc/use2.mkv` g055-g060); its MenuHorizontal takes Enter for the lit word on the item menu and the VIEW
   page (DOSBox: '.' Enter on TRADE opens TRADE TO?; ours ignored Enter there, Pool's rule). Lab ck113: ours equal.
   **Main chat 200 (checks 750-754):** **the ending** (ending.pas WinGame, eclvm.pas EclProgram 8): six screens typed
   into the box as PRINTs over the screen the fight left (animations 74, 75, 77 in the view, the knight's head and body
   65, BIGPIC 122 in the overland layout, fireworks until a key), then every member healed and up, 0x4CFD 255 (BEGIN
   refused), the hall's mask 0xFF and the session's free training (victoryStart: TRAIN asks no fee; a load or a new game
   clears it), and the hall's menu: the game ends at EXIT TO DOS (the "You've won. Save before quitting?" question comes
   only after a BEGIN, which the won game refuses). `scripts/ui/curse_ending.gd`, game.json "ending" (the words read from
   GAME.OVR). **The paladin's HEAL and CURE** on VIEW (viewchar.pas; game.json "paladin"; START.EXE's six disease
   effects at DS 0x996); EffRecentCure's refill at the effect's end (spell_caster.gd). **The hall:** TRAIN works the class
   stats out again (VIEW's THAC0 at once); the sheet has no portrait; a menu letter leaves menuChoice on its word in charMenu
   'C D M T H V A R L S B E J' (VIEW's bar then lights its sixth word); BEGIN draws no place line (it comes back with the
   walking screen).
   **Main chat 201 (checks 755-756):** the temple's preserving room and biers equal; **the encounter menu takes Enter as
   its lit word** in Curse, as MENU_HORIZONTAL (DOSBox twice at the rakshasa's hall, 9,6 of the ruins; frames-only
   `chk9055`).
   **Main chat 343:** **a script's WHO: Esc does nothing** (*seen*, pl.py from the Player's `p93a2_c2_knives`, the
   sewers' climb, ECL2.3 0xAE1B WHO WILL CLIMB?, frames `data/c343/w23/w23k0-k11`: End End lit DURGIN then FAELAR, Esc
   kept FAELAR and the question, Home DURGIN, Up / Down nothing, Enter took FAELAR; second look Talonius' Curse
   MenuHorizontal, Escape returns no key, and SelectChar with no EXIT goes on asking). Ours did Pool's (Esc un-lit the
   member): ecl.json `who_esc_ignored`; ours `data/w343/c_who1` equal after. Home / End step as Pool's; ours keeps Up /
   Down as well (P33).
   **Main chat 344:** two "not seen" items in CREATE, seen and equal (pl.py, slot B from `tr/s`, dice 11111111; frames
   `data/w344/mu`): **an elf MAGIC-USER/THIEF starts LEVEL 3/4, EXP 8333** (m13, second look a reroll m14: 3/4, 8333;
   game.json chargen experience 16: 8333, the free training as check 693's three classes); **the icon editor's colour
   list reads WEAPON BODY HAIR SHIELD ARM LEG EXIT after 1ST-COLOR, FACE in HAIR's place after 2ND-COLOR** (i02, i03;
   second look i04). In Curse's lists End steps one row down (End x6 reaches MAGIC-USER/THIEF from FIGHTER).
8. **Combat** (cbtacts, combatst, combatai, cbtmap, magic, effhndlr; Combat's lane): backstab's rule (**the facing
   toward the first striker, seen**; only for a foe on the view, seen); terrain's step cost and the dearer step
   refused with CAN'T GO THERE (seen); Confusion, Fumble and Fire Shield as seen; Cloudkill by the highest level, range 2 (seen); Feeblemind's 3 on readying an Intelligence item (seen), AC and damage; the code-5 target picks (Charm Monsters, Faerie Fire: seen); a
   human in armour casting on QUICK only (seen); "<NAME> CASTS A SPELL" before every cast; the stall end as a win;
   the blows' two stops; direction, steps and free attacks on leaving; the computer's aim and target lists; QUICK
   members bandaging (seen); who walks up; area spells near allies (a QUICK member's, with quick magic on: seen); the arenas per game; the view following only seen
   creatures; a falling figure's 9-flash; clouds in the step probe; magic resistance turned round; Blink, Mirror
   Image, Lightning Bolt, Dispel Magic, Remove Curse, Stinking Cloud, Enlarge, Strength and Magic Missile per game;
   the new cleric, druid and magic-user spells and the monsters' new powers (seen: the medusa's aimed gaze, the hug, engulf, the close fire breath, the eye rays, the acid
   breath, the dracolich's fire breath and paralysing cold touch, the slug's acid spit; the dracolich's gaze never
   fires, as the original).

## How the checklist was made (main chat 167, 2026-11-29)

A first, mechanical pass (lab `data/c167/cc/`: `rcmp.py` lists each unit's procedures and functions in both rebuilds
and compares their bodies with comments and blank space dropped, `rcmp.tsv`; `mkdoc.py` writes the list below). 1,118
routines by name: 23 alike in text, 531 in both but changed, 355 only in Curse, 209 only in Pool. The two rebuilds are
written separately, so "changed" often means rewritten, not a different rule, and many "new" and "gone" names are the
same routine renamed (above all the effect handlers in `effhndlr` and the spells in `magic`). Read in this order: the
units the main path runs first (the ECL machine, the camp, the character rules, combat), then the rest.

## Read

Each line: the routine read (Pool's name / Curse's), what Curse does differently, what ours must change, or "as Pool".
Not yet checked in DOSBox unless it says so.

**eclvm** (main chat 168, 2026-11-30; every routine; the later lines from a reading agent, spot-checked: CLOCK, ROB)
- *The script memory's named cells move* (the rebuilds' address tables): Pool's 0x49xx block sits at 0x4Bxx in Curse
  (+0x200: the 3D-view flag 0x49E6 -> 0x4BE6, no-automap 0x49FB -> 0x4BFB) and Pool's 0x6Dxx-0x6Exx at 0x7Exx-0x7Fxx
  (+0x1100: the approach distance 0x6DC1 -> 0x7EC1, the move lock's neighbours 0x6DCA / 0x6DCB, the training mask
  0x6DA8 -> 0x7EA8, the party size 0x6E3E -> 0x7F3E). Ours: every address `ecl_vm.gd` and `main.gd` name becomes the
  game's (a table per game, not constants). New in Curse's table: the previous script id 0x4BF2, game won 0x4CFD.
- *Dispatch* (ExecNextEclCmd / DispatchEclCommand): Pool's 0x00-0x3D as before; Curse adds 0x3E DUMP, 0x3F FIND
  SPECIAL, 0x40 DESTROY ITEMS (ours decodes all three already, from the format notes, as NPC_REMOVE, HAS_EFFECT,
  DESTROY_ITEM).
- *0x3E DUMP* (EclDump): removes the current member whatever the NPC flag; the member before becomes current (the next
  one when it was the first), and is kept as the one to restore; the party list is redrawn. Ours removes an NPC only and
  keeps the index: must follow Curse.
- *0x3F FIND SPECIAL* (EclFindSpecial): equal when the current member has the effect, else not equal. As ours.
- *0x40 DESTROY ITEMS* (EclDestroyItems): every member loses the items of the type, then each record is worked out
  again (RecalcStats: the cached load, movement, THAC0, AC). Ours drops the items only: add `refresh_load_word()` for
  each member.
- *0x3C* (EclProtection): Pool prints a rune text (PRINT_RUNES in ours); Curse asks the copy-protection question and
  redraws the screen. Ours: Curse's opcode is a different routine (whether ours asks anything is a design question).
- *PROGRAM* (EclProgram): 0, 8 and 9 as Pool (the main menu, the win, camp); Curse's 8 also marks the game won (0x4CFD =
  255), opens training to every class (the mask 0xFF), heals and revives the whole party (HP to max, status okay,
  enabled), runs the main menu, asks "YOU'VE WON. SAVE BEFORE QUITTING?" and quits; new 3: the party defeated, the
  script ends. Ours: Curse's 8 and 3.
- *COMBAT* (EclCombat): as Pool but for Curse's overlay loading (the shop, temple, treasure and fight units primed
  around each; the overland picture reloaded after a fight on the map). As Pool for ours.
- *EXIT* (EclExit): as Pool.
- *After a script switch* (NewEclDone): Curse has no wilderness scripts (Pool's 25-27 set the location type there, and
  26 runs the Yarash ending check); when the entry didn't switch again it stores the script id as the previous script
  (0x4BF2); it runs entries 5, 1 and 2 as Pool (Pool's 2 is the search entry); each switch frees the picture and its
  animation first. Ours: the previous-script cell; no wilderness types for Curse.
- As Pool (renames, Curse's overlay loading or a trace line only): the script runner (CallEclScript), AND / OR,
  APPROACH, COMPARE, FIND ITEM, GET TABLE, GOTO, the IFs, INPUT NUMBER / STRING, LOAD MONSTER (at most 63, a count of 0
  loads 1), ON GOTO / GOSUB, PARLAY, PARTY SURPRISE, PRINT, PRINT RETURN, RANDOM, SAVE, SAVE TABLE, SETUP MONSTER,
  SPRITE OFF, VERTICAL MENU, WHO, CLEAR MONSTERS, entering camp, the write into the character cells.
- *0x34 CLOCK* (EclClock): **two operands in Curse** (an amount and a time unit), one in Pool (which read an unset byte
  for its variable). Ours' opcode table gives 0x34 one operand: for Curse every script after a CLOCK would decode
  wrongly. The table's arities become per game. Checked in the rebuild twice (main chat 168). **Seen in Curse's own
  scripts (main chat 169):** ECL1 blocks 80 and 81 (the travel menu's "HOW WILL YOU GET TO") hold `34 01 06 4C 00 04`
  then a GOTO: two operands decode as CLOCK [0x4C06] days (unit 4 = the day cell, 0x4BCA) and the GOTO; one operand
  makes the 4 an EXIT and loses the GOTO. The other opcodes' operand counts match Pool's in both rebuilds (a compare of
  every handler's operand loads); Silver Blades' CLOCK takes two too. `tools/ecl.py` decodes CLOCK with two in blocks
  loaded at 0x8000 (Curse and Silver Blades: 25 and 22 blocks, no errors; Pool's 29 unchanged).
- *DIVIDE* (EclArith / EclArithmetic): Curse also stores the remainder at 0x7F3F. Ours: that write for Curse.
- *RETURN* (EclReturn): with an empty GOSUB stack Curse runs EXIT (the stack cleared, the text cursor reset); Pool only
  stepped past it. Ours: Curse's goes through EXIT.
- *ADD NPC* (EclAddNpc): Curse drops Pool's rule that monster 24 joins hostile. Ours has no such rule: as Pool.
- *LOAD CHARACTER* (EclLoadChar / EclLoadCharacter): an index past the party's end raises a "not found" flag; the next
  read of the character cell at offset 0x100 gives 0 once and clears it (else 1 for an enabled member, 0x80 not).
  Ours: the flag and the one-shot read.
- *CHECK PARTY* (EclCheckParty): keys are the address less 0x7FFF; Curse covers all eight thief skills (offsets
  0xA5-0xAC: 0x80A4-0x80AB), Pool only one (0x6BA7); the movement key is 0x9F (not sure: the cells' movement sits at
  0x11B; maybe the original's slip). Ours: `_party_check` takes Curse's keys and record layout.
  **Curse's scripts (main chat 169, every block disassembled):** one CHECK PARTY in all, ECL4 block 32 0x8A42 (the
  off-duty Zhentarim with loose purses), keyed 0x7CA5: Pool's pick-pockets cell moved +0x1100, not the 0x80A5 Curse's
  handler takes, so by the rebuild it writes nothing, the result cell 0x7F79 keeps the 0 the AND before it left, and the
  pickpocket offer after it never shows. No script uses the movement key. **Seen in DOSBox twice (main chat 169):** the
  shipped party (TRAVIS a thief 5) stepping onto Zhentil Keep's 13,7 (map 32, event code 30) from 13,6 gets "SOME
  ZHENTIL KEEP GUARDS COME CRASHING OUT OF THE TAVERN..." (the 0x8D8E branch); the save after: 0x4CE5 = 2 (the branch
  ran), 0x7F79 = 0 (lab `data/c169/clk/`, saves H and I). The original's slip: the offer is unreachable. Ours: as a
  slip under the original-bugs rule (play may offer it; checks run as the original).
- *PARTY STRENGTH* (EclPartyStr / EclPartyStrength): magic-user and cleric levels count the earlier class's levels too
  when that class is active (dual class). Ours: `party_strength()` for Curse.
- *DAMAGE* (EclDamage): new bit 0x10, the full damage even on a made save (all three save paths). Ours: the bit for
  Curse (Pool's DAMAGE never sets it).
- *ROB* (EclRob): the item chance is argument 3 in Curse (Pool used argument 2, the money's percentage, for both;
  checked). Ours: `_rob` reads the third for Curse.
- *SPELL 0x3B* (EclSpell): Pool's broken search fixed: each member in turn, memorized slots 1-101 from 1 each time;
  writes the slot and the member's index from 0; none found: slot 255 and the last member's index. Ours' Pool
  emulation stays Pool's; Curse's is the plain search.
- *SURPRISE 0x23* (EclSurprise): the same dice, but Curse writes the result outside the script banks (0x02CB), so the
  surprise cell 0x7ECB is never set by it (per the rebuild). **Moot for Curse's own scripts (main chat 169):** none
  uses SURPRISE; they write 0x7ECB themselves (0, 1 or 2, about 20 places).
- *CLEAR BOX 0x3D* (EclClearBox): Curse redraws the view frame, the party list and the place line, puts back the
  picture's first frame and marks the box cleared (EXIT unmarks it); Pool only blanked the view for 0x3C's text.
  Ours: a Curse branch.
- *CALL 0x2D* (EclCall): the refresh key is 0x2E10 (Pool 0x2C90; Curse also reads the wall ahead again), the sound key
  0xB200 (Pool 0xBA03; an unknown sound plays the footstep); the duels, the step ahead (0xC01E) and the wall read
  (0xC018) as Pool; new 0x6803: the picture's next animation frame (wrapping), then a pause. Ours: those keys for Curse.
  Curse's scripts call only four keys (main chat 169): 0x2E10 124 times, 0xB200 19, 0xC01E 13, 0x6803 11 (no duel, no
  wall read).
- *PICTURE* (EclPicture): ids from 120 (0x78) are full-screen pictures; others an animation, or a portrait when the head
  cell 0x7EE1 is set; no window frame outdoors. Ours: the full-screen path.
- *LOAD FILES / PIECES* (EclLoadFiles): outdoors (0x4BE6 = 0) with argument 3 not 0xFF Curse loads the overland picture
  0x79 (unless the village picture 80 is up), where Pool loaded its wilderness tiles; slots 1 and 3 load only when not
  0xFF. Ours: Pool's wilderness test stays Pool's; Curse's overland picture.
- *NEW ECL* (EclNewEcl): no check that the file exists; "files loaded" kept; the encounter flags cleared. Ours: keep
  files-loaded for Curse.
- *ENCOUNTER MENU* (EclEncounter): outdoors the message window isn't cleared between rounds and the picture isn't
  animated (nor under the village picture); the rules as Pool. Ours: the outdoor drawing.
- *HORIZONTAL MENU* (EclHMenu): the one-choice prompt Curse rewrites reads "PRESS BUTTON OR RETURN TO CONTINUE." (the
  full stop). Ours: Curse's words.
- *TREASURE* (EclTreasure): the random item's dice change: a second roll of 48-49 gives item 59; the 91-98 branch rolls
  d15 (1-9: 71, 10: 84, 11-15: 79); a first roll of 99-100 gives 59; the rest as Pool. Ours: a Curse table in the
  treasure maker (content). **Main chat 186, done** (TreasureMaker's Curse rules, game.json "random_items"; with
  LOAD_MON's colour d6s gone, `monster_colour_dice` false): h5's 1574 draws equal the original's from draw 1 and saved
  game H's XP equals (Combat Chats 92-93's request).
- *The game loop* (GameLoop): with the previous-script cell 0 Curse starts script 1; the demo runs script 82; the
  overland screen whenever 0x4BE6 = 0 (Pool: its three wilderness scripts only); a load doesn't reload the script; the
  footstep cells 0x4BF0 / 0x4BF1. Ours: the start and load paths for Curse.
- *Worth a DOSBox look first:* the pickpocket check (above); CALL 0x2E10 / 0x6803 on the first maps; the overland
  picture and full-screen ids. (Settled from Curse's scripts, main chat 169: CLOCK's two operands; SURPRISE and CHECK
  PARTY's movement key are never used.)

**camp** (main chat 168; from the rebuilds, not yet seen in DOSBox)
- *The camp menu* (CampMainMenu): SAVE VIEW MAGIC REST ALTER FIX EXIT, FIX always there (checked in the rebuild); the
  prompt "CAMP:" with no space; the loaded picture noted at camp and reloaded on leaving when its file starts "PIC";
  the shared menu highlight reset before VIEW, MAGIC, REST and ALTER. Ours: FIX on for Curse (Pool's is a setting);
  the highlight reset.
- *FIX* (Curse's camp fix): nothing unless someone is short of HP. It first rolls every cure an okay member has
  memorized (Cure Light 1d8, Serious 2d8+1, Critical 3d8+3; the spells stay). The rest: per okay member 240 minutes with
  first-level cleric slots, 360 with fourth- or fifth-level ones, plus 15 / 60 / 75 a slot of those levels; the longest
  member's. A heal budget (27 a member with first-level slots, plus 78 with fifth-level or 34 with fourth-level) shortens
  the rest by the whole ratio when the party is short of fewer HP. Quirks: the budget's start isn't set (seen: 14, below); a
  member not okay repeats the previous member's times. No rest menu, no countdown, no key stops it, but it can be
  interrupted, heals 1 HP a day and memorizes as REST does. Uninterrupted: each slot rolls again (1d8 / 2d8+1 / 3d8+3)
  and the total heals the party in order to each maximum, the clock put back; interrupted: nobody healed, not even by
  the first rolls. Ours (Pool's QoL FIX): first-level slots and Cure Light only, skips members not okay, shows the rest
  display: Curse's rules to follow.
- **FIX seen in DOSBox five times (main chat 173, Tilverton 6,14, the tavern party: SHARA cleric 5, five first-level
  slots, no cures memorized; HP lowered in memory, lab `data/c173/rs/hp.py`):** no menu, no rest-time line, no text:
  the camp menu comes straight back with the clock moved on (the "put back" above is the rest-time setting, not the
  clock). MATHEW 15/49 and MARK 20/51 (65 short): 5:15 (240 + 5 x 15), MATHEW +23, MARK nothing (one 5d8 budget,
  in party order); again (42 short): 5:15, MATHEW +11 to full, MARK +20. With fewer short the rest shrinks: **11 short
  1:45, 5 short 0:40, 10 short 1:20** (315 divided by 3, 8, 4; the 5-minute steps round up), so the budget's start
  behaves as 40-43 here, not 27: the unset start is real; ours takes the budget from these (a second party to pin it).
- **FIX's budget start pinned: 14** (main chat 174, four more rests, the same party at Tilverton 6,14, MATHEW given one
  first-level cleric slot in memory at +0x12D for a second cleric (the record's cleric slots +0x12D.. by level; SHARA
  5, 5, 2), HP lowered with `rs/hp.py`, slot pokes with lab `data/c174/fx/poke.py`): two clerics, 11 short: 0:55 (315
  div 6); one cleric, 21 short: 5:15 (ratio 1, so the budget is at most 41); two clerics, 34 short: 2:40 (315 div 2, so
  at least 68); again after VIEW first: 2:40. The budget is **14 + 27 for each okay member with first-level cleric
  slots** (+34 / +78 for fourth / fifth), every one of the eight rests (chat 173's three included) fits 14 and no other
  start; the rest rounds up to 5 minutes (157 -> 2:40). The rebuild leaves the counter unset (a stack leftover): the
  original's 14 is steady across boots and with VIEW first. Ours: start the budget at 14.
- **FIX by Curse's rules: main chat 216, done** (`scripts/game/camp_fix.gd`, game.json `camp_rest`; Talonius' Curse
  camp.pas CampFixMenu, read only): the memorized cures rolled first, the slot times and the budget from 14, a member
  not OKAY repeating the previous one's times, no rest display, no key stopping it, the slots rolled after and the pool
  healed in order. **Checks 841** (s826 with four members at 1 HP, 277 short: 10:45; ALWYN and GARRET full, NESSA
  1 -> 35, DURGIN and FAELAR untouched) and **843** (GARRET unconscious after TOMAS, 149 short: 5:25, the repeat
  quirk: budget 329, not 224): MATCH, dice for dice. **Seen:** an unconscious member healed by FIX keeps status 4 at
  full HP (RestoreHitPoints wakes only a member whose fight flag is clear): original-bugs C15 (ours wakes it with
  ORIGINAL'S BUGS off). Check 842 is 843 made before the record was whole (+0x10D): held, never sealed.
- *REST* (CampRestMenu / RestForSpellPrep, gametime's rest): the time as Pool (4 or 6 hours plus 15 minutes a spell
  level); the menu "REST DAYS HOURS MINS ADD SUBTRACT EXIT" (D, A, S) for Pool's "REST DAYS HOURS MINS INC DEC EXIT"
  (Y, I, D) with single spaces (**main chat 217, seen and fixed:** ours had Pool's menu in Curse, D was DEC; game.json
  `camp_rest.menu`, check 845; the lit word inverse); the interruption "YOUR REPOSE IS SUDDENLY INTERRUPTED!" (Pool: "THE PARTY IS RUDELY
  INTERRUPTED!"; main chat 216: ours' line and its pause, game speed x 0.1 s (PauseOnly; Pool's 0.225), per
  game, game.json `camp_rest`; the string is in Curse's GAME.OVR); healing as Pool (1 HP a day); Pool's preparation timer wraps below 0, Curse's stops at 0 (no 256-step
  pause after a spent scroll). Ours: the words, keys and columns per game; the wrap Pool's only.
- *Memorized spells and slots*: Pool 21 memorized, 2 classes x 3 levels; Curse 84, 3 classes (cleric, druid,
  magic-user) x 5 levels; the rules as Pool. Ours: `party_member.gd`'s 21 and `spell_slots` per game.
- *MEMORIZE's slot lines* (DisplaySpellSlots): five levels a class and a druid line between the cleric's and the
  magic-user's. Ours: the same.
- *DISPLAY* (CampDisplayMenu): new labels for the same effect numbers (4 Dispel Evil, 7 Faerie Fire, 27 Fumbling, 31
  Helpless, 35 Confused, 44 Cause Disease, 50 / 54 Hot / Cold Fire Shield, 55 Poisoned, 59 Regenerating, 61 Fire
  Resistance, 63 Minor Globe of Invulnerability, 68, 69, 71, 72, 73, 77, 89); effect 13 named by spell searches spells
  1-56 only (Curse has 100: later ones show "FUNKY--n"). Ours: DISPLAY's names as content.
- *ALTER's PICS* (CampAlterMenu): Pool's "MONSTERS ON/OFF PORTRAITS ON/OFF EXIT" (M, P) becomes "PICS ON ANIMATION
  ON/OFF EXIT" (P, A; with pics off only "PICS OFF EXIT"); ICON opens Curse's portrait editor. Ours: the toggles and
  ICON per game.
  **Seen in DOSBox, equal (main chat 345,** pl.py, the lab's slot A: BEGIN, the two opening pages at 7,13 E, frames
  `data/w345/pics`; ours `data/w343/c_pa`, `c_pb` from the same slot, `data/w345/coursA.sh` with SLOT=A; whole frames
  equal but the camp picture's fire, an animation phase): CAMP's row reads "CAMP:SAVE VIEW MAGIC REST ALTER FIX EXIT"
  (no space, FIX there), ALTER's "ALTER: ORDER DROP SPEED ICON PICS EXIT"; P opens "PICS ON  ANIMATION ON  EXIT", A
  swaps ANIMATION ON / OFF, P gives "PICS OFF  EXIT" (A does nothing then), P again "PICS ON" with ANIMATION as it
  was; E back to ALTER with SPEED lit. Row 24 equal pixel for pixel in all 14 frames (two runs, keys `p a a p p e` and
  `p p a p a e e`).
- *CAST from camp* (NoncombatCastMenu): the list keeps its highlight after a cast (Pool goes back to the start); no
  frame round the message area. Ours: keep the highlight for Curse.
- **Seen in DOSBox (main chat 212, check 826, lab `data/c212/ck220`):** after ALWYN's CURE SERIOUS WOUNDS the list comes back with the light on the same row (on the next row's spell when the level's last copy went: SLAY LIVING); at the lab's speed no heal line stays up. Ours lit the last spell (Combat's ready edit, `ck221/cast_keeps_light.diff`). **Spell ids 58, 67, 71** are Curse's Cure Serious Wounds, Neutralize Poison and Cure Critical Wounds, Pool's item powers on the same numbers (Keoghtom's Ointment, the Manual): ours' camp cast ran Pool's (fixed: game.json `camp_spells`; the original's cure 10 -> 26 HP). Not yet: 56 Restoration and 75 Raise Dead outside fights. **Main chat 216:** 43 and 89 Remove Curse outside fights are one Curse handler: a Bestow Curse effect goes, else the first cursed item is unreadied with its curse byte kept ("HAS AN ITEM UN-CURSED"); Pool's cleared the byte (check 844: MATCH after the fix). 85 Fire Shield in camp asks FLAME TYPE (effects 50 / 54 and 143): ours adds nothing (request to Combat, known-differences). **Main chat 217:** 69 Protection from Evil 10' Radius (WHOM) and 88 Minor Globe (the caster) from camp: equal (check 846).
- **Seen in DOSBox (main chat 213, checks 827-829, lab `data/c213/rd`, `rst`):** Raise Dead from camp (TOMAS on GARRET, a dead human fighter 9, CON 16, 90 max, rolled 68): OKAY, CON 15, 1 of 70 HP (the CON recount from the rolled HP and levelAtChange 7; ours fixed: game.json `camp_spells` 75); on FAELAR (an elf) nothing, the spell spent. Restoration is cleric level 7 in Curse's table (no slot reaches it), so outside fights it comes only from a scroll: READY the scroll first ("Must be Readied"), USE, the scroll's page, WHOM; GARRET drained to fighter 8 back to 9, 80 -> 90 HP, XP 200,000 -> 250,001 (ours already equal: LevelDrain.restore). In the CAST and WHOM lists End / Home move the light (Down does nothing); in VIEW's item list End moves it too.
- As Pool: MAGIC's menu, DROP, SPEED, ORDER (SELECT EXIT / PLACE EXIT) and its moves, the spell-activity tests and
  resets, and gametime's memorize and scribe ends.

**charhlp** (main chat 168; a reading agent's lines, from the rebuilds; not yet seen in DOSBox)
- *Working a record out* (RecalcStats): slots, coins in the load, the AC parts, the ring-or-magic-armour rule, rear AC 2
  worse, THAC0 and damage as Pool. Pool's Bag of Holding (up to 5000 coins off the load with a readied item of name
  part 186) never fires in Curse (its flag is never set); the sweep level (+0x6B) adds the old fighter level when the
  earlier class counts again (a human above its old level), still for a race only, else 1. AC is two bytes, front then
  rear. Ours: never had the bag. **Main chat 215:** `combat.gd`'s sweep caps by the current fighter level (+0x98) only,
  so a dual-class human above its old fighter level sweeps 1 where the original's attack level is the old level
  (Combat's: board request, known-differences). Below the old level both give 1. Check 834 (DOSBox, Tilverton's hall: a
  fighter 9 to MAGIC-USER): the saved +0xDD stays 9 after the change in the original (no recalc before the save), as
  ours.
- *Caster level* (GetCasterLevel): Curse returns 6 for a caster with no cleric or magic-user level and paladin below 9,
  ranger below 8; then the cleric list the higher of cleric level and paladin less 8; the druid list (new) ranger less 7
  (not below 0); the magic-user list the higher of magic-user level and ranger less 8; the special list 12; each adds the
  old level when the earlier class counts; from an item 6 but the special list. Ours: `_curse_caster_level()` (game.json
  `curse_caster_level`, Combat Chat 103) has all of it, the druid list, the ranger branch and the old levels (main chat
  214: the line here was stale). **Seen in DOSBox (main chat 215, check 833):** a ranger 10's camp Invisibility to
  Animals (80) gives .FX `45 0d00 03` (10 + 3 rounds, strength 3: ranger less 7) and Shield (19) `11 0a00 02` (5 x 2,
  strength 2: ranger less 8). MATCH on main.
- *Forgetting a cast spell* (RemoveSpell): any creature, 84 slots (Pool 21). Ours: the 21 per game. **Main chat 186:**
  the first slot holding the spell goes to 0 (RecordMap._place; h5's save H: ALWYN, TOMAS, FAELAR equal).
- *The place line* (PrintMiscInfo / PrintPositionAndTime): no wilderness offsets (Pool adds 13 / 26 on its wilderness
  maps); nothing on the overland map. Ours: per game.
- *The screen's layout* (DisplayNoncombatInterface): one 3D-view state; a new overland state draws the map only (no party
  list, no place line); the shop and temple show the village picture when it is loaded, else the portrait, and now draw
  the party list and place line; Pool's wilderness screen is gone. The party list (DisplayParty) likewise not on the
  overland map. Ours: an overland layout and the village picture. **Seen equal (main chat 217, lab `data/c217/ov`,
  check 705's start at Voonlar):** the map with its place text, ENTER CITY JOURNEY ON CAMP SEARCH AREA, and JOURNEY
  ON's HOW WILL YOU GET TO SHADOWDALE? / TRAIL WILDERNESS EXIT: three frames equal DOSBox's cell for cell (as chats 191-192).
- *Picking a member* (SelectChar): E or Escape clears the pick only when EXIT is offered (Pool either way). Ours: check
  the pick menus for Curse.
  **Main chat 346, seen (pl.py, the lab's slot A at 7,13 E, MATHEW the paladin's VIEW; frames `data/w346`, ours
  `data/w343/c_t2` from the same slot, 22 frames pixel-equal after the fix):** TRADE TO? (coins) opens on MATHEW; Esc takes
  the light off and the question stays (o02-o03); Home from no one lights PHILIPPE (o04); E back to the sheet with DROP
  lit (o05, as ours); Enter with no one back with TRADE lit (o10). **Difference (main path, fixed):** the pick opens on
  the last member *chosen* on this VIEW, not on the one lit when Esc or E left it (p01-p05: MARK chosen earlier, End End
  to LEDERA, Esc, E, TRADE: MARK lit; ours lit LEDERA; second look Talonius' viewchar.pas tradeTarget, read only; Pool's
  the same). **HEAL WHOM? / CURE WHOM?** as TRADE TO?: Esc takes the light off and stays, E leaves DROP lit, Enter with
  no one TRADE (q01-q07; ours left on Esc with TRADE lit: game.json menus `heal_whom_as_trade`, Curse only until Pool's
  and Silver's are seen). The coin menu after TRADE TO? reads SELECT TYPE OF COIN  SELECT EXIT, Esc back to the sheet (o07-o08; seen in main chat 175).
  **CAST SPELL ON WHOM (a scroll's), main chat 346, seen** (pl.py, the Player's `p117a2_r6_pile` in slot H, FAELAR's
  MU scroll: READY it, USE, REMOVE CURSE, CAST; frames `data/w346/s01-s13`, ours `data/w343/c_sc`, 8 frames equal after):
  the pick opens on the caster; Home to NESSA, Esc (no one lit, the question stays), E back to the items; USE, CAST again:
  **FAELAR lit** (ours lit NESSA, the member lit when Esc took the light off). **Difference (main path, fixed,
  game-wide):** the original passes its castTarget itself to SelectChar, so Esc / E leave no one and the next pick opens
  on the viewed member; after a cast, on the one cast on (second look Talonius' Curse magic.pas lastSpellTarget and Pool's
  castTarget, read only). A Curse scroll is USEd only when readied (USE on an unreadied one did nothing; Enter took READY).
  **CAST SPELL ON WHOM, one target for camp CAST and VIEW's scroll, main chat 347, seen** (pl.py, the same save in slot H:
  ENCAMP, MAGIC, ALWYN's CAST, CURE SERIOUS WOUNDS on NESSA (End End from ALWYN), EXIT, EXIT, VIEW FAELAR, ITEMS, his
  REMOVE CURSE scroll, CAST: **NESSA lit** (frame `data/w347/a08`); second run, MAGIC, CAST (ALWYN lit again: CAST's
  entry clears it), CURE SERIOUS WOUNDS on TOMAS, EXIT, MAGIC's EXIT, VIEW FAELAR, the scroll: **TOMAS lit** (`b05`).
  Ours lit FAELAR both times. **Difference (main path, fixed, game-wide):** the original keeps one castTarget for the
  session: the camp's or the adventure menu's CAST and VIEW's scroll / item pick share it; CAST's entry, leaving camp and
  the game's start clear it; neither VIEW's entry nor MAGIC's EXIT does (second look: the two runs, and Talonius' Curse
  camp.pas NoncombatCastMenu / CampMainMenu, magic.pas lastSpellTarget, and Pool's castTarget, read only: alike). Ours:
  `EclVM.cast_target`. Ours from the save after the fix (`data/w343/c_sh`, k28 / k58): pixel-equal but the camp fire.
  **The adventure menu's CAST, then VIEW's scroll, main chat 348, seen, equal** (pl.py, the same save in slot H): End
  End to ALWYN, CAST, CURE SERIOUS WOUNDS: ALWYN lit (`data/w348/a04`), End End, Enter on NESSA (the spell list stays
  up after the cast; E back to AREA); End x3 to FAELAR, VIEW, ITEMS, READY the scroll, USE, REMOVE CURSE, CAST:
  **NESSA lit** (`a13`); E x3, Home x3 to ALWYN, CAST: ALWYN lit again (`b04`: the entry clears it), on TOMAS, then the
  scroll: **TOMAS lit** (`b09`). Ours (`data/w343/c_x348`, k05 k25 k34 k52): the four frames pixel-equal.
  **DISPLAY's effect names, main chat 348, seen, equal** (the same save): ENCAMP, MAGIC, TOMAS's RESIST FIRE on
  himself, NESSA's ENLARGE on herself, DISPLAY: each member's name, then " <NO SPELL EFFECTS>" or the effect's spell
  name: TOMAS **RESIST FIRE**; NESSA none (Enlarge's effect isn't on DISPLAY's list; the save's .FX files on DURGIN
  and FAELAR show none either) (`data/w348/d10`; second look: camp.pas CampDisplayMenu, the listed effect ids named
  by the spell that sets them, read only). Ours (`data/w343/c_d348` k23): pixel-equal; the target picks equal but the
  camp fire.
  **The shop's TAKE / POOL coin menu, main chat 349, seen; one difference, fixed** (pl.py, the lab's slot A, the walk
  from 7,13 E to Tilverton's General Store at 2,3, YES): BUY VIEW POOL APPRAISE EXIT, POOL gives BUY VIEW TAKE POOL
  SHARE APPRAISE EXIT with TAKE lit (the same index as POOL's); TAKE: "PLATINUM 1800" at row 2, SELECT TYPE OF COIN
  SELECT EXIT with SELECT lit; S: HOW MUCH PLATINUM WILL YOU TAKE?; 100 Enter: back to the coin menu, PLATINUM 1700;
  MATHEW's sheet PLATINUM 100, ENCUMBRANCE 100; leaving with coins pooled: "AS YOU LEAVE THE SHOPKEEPER SAYS, ...
  LEFT SOME MONEY HERE." YES NO (`data/w349/s01`-`s08`). All equal in ours (`data/w343/c_t6`) but **the shop's menu
  after the coin menu's EXIT: the original lights VIEW** (the one shared light: the coin menu leaves it on EXIT, its
  second word; `s07`, second run `u02`), **ours lit TAKE**; and **Esc from the coin menu lights BUY** (the light stays
  on the coin menu's lit SELECT; `u04`); second look: menucore.pas MenuVertical (sets the light to 1 on entry) and
  MenuHorizontal (moves it only for a letter or Enter), read only. **Fixed** (shop_screen.gd: a two-word coin menu
  keeps the shared light; Pool's one-word EXIT still lights TAKE; Pools keeps its own light): `c_t6` k42, k44, k46
  pixel-equal to `s07`, `u02`, `u04`.
  **The loot pile's coin list on Esc, main chat 350, seen; one difference, fixed** (pl.py, check 737's start in slot
  G, the RandSeed set to 11111111 as the check's tpseed, the check's walk to the elegant bedroom at ECL6 10,12; YES,
  Enter): VIEW TAKE POOL SHARE EXIT with VIEW lit; T (coins and gems only, no items) goes straight to "PLATINUM 5000",
  GEMS 12, JEWELRY 15, SELECT TYPE OF COIN SELECT EXIT with SELECT lit; **Esc lights VIEW** (the list's lit SELECT,
  the one shared light; `data/w350/p05`, second look T Esc again `p09`-`p10`, and menucore.pas, read only), **ours
  lit TAKE** (by the code: Esc ran as EXIT, the second word). Right at the menu doesn't move the light in the
  original (Enter then opened VIEW's sheet, `p06`-`p07`). **Fixed** (treasure_screen.gd: Esc from a two-word coin
  menu keeps the list's light, as Silver's, Pools' and Death Knights' list_exit_keeps_light; EXIT still lights its
  place, check 737): ours `data/w343/c_t350` k24, k25, k27 pixel-equal to `p04`, `p05`, `p10`. Champions takes the
  same rule (its coin menu is SELECT EXIT; not seen).
  **The loot pile's TAKE menu and item list on Esc, main chat 351, seen; two differences, fixed** (pl.py, check 723's
  start in slot G, RandSeed 11111111, Right Up K Return Return: the guild's treasure room, VIEW TAKE POOL SHARE EXIT
  with VIEW lit, lab `data/w351`): **T opens TAKE: MONEY ITEMS EXIT with ITEMS lit** (TAKE's place: the hotkey sets
  the one light and LootTakeMenu leaves it; `q04`; menucore.pas and postcbt.pas, read only), **ours lit MONEY**
  (Curse's first_word_on_open reset it at loot_take). I: ITEMS: TAKE EXIT with TAKE lit (`q05`); **Esc lights MONEY**
  (`q06`, second look `q08`), **ours ITEMS**; EXIT lights ITEMS (`q10`), as ours. **Fixed** (game.json loot
  `take_keeps_light`, read in treasure_screen.gd, and `list_exit_keeps_light`, Silver's / Pools' / Death Knights'):
  ours `data/w343/c_t351c` k06-k11 pixel-equal to `q03`-`q07`, `q10`. Not seen: the list straight from the menu (a
  pile with items and no coins; by the shared light Esc lights VIEW, EXIT TAKE, as Silver's).
  **The item list straight from the menu, main chat 352, seen; equal** (pl.py, check 1064's start in slot G, RandSeed
  11111111, Up Return Left Up y Return: Tilverton's hideout, the armoury's metal box; lab `data/w352`): VIEW TAKE POOL
  EXIT (no SHARE: no coins; `s02`); **T opens ITEMS: TAKE EXIT at once** (NECKLACE, ELFIN CHAIN MAIL, two LONG SWORDs,
  BRACERS, MACE, FLAIL; `s03`); **Esc lights VIEW** (`s04`, second look T Esc again `s08`); **EXIT lights TAKE**
  (`s06`). Ours `data/w343/c_t352` k07-k13 pixel-equal to `s02`-`s08`. (Check 1266's ashen remains, the dark pit, have
  coins too: TAKE: MONEY ITEMS EXIT with ITEMS lit, as main 351's fix, `r07`.)
  **Esc at TAKE: MONEY ITEMS EXIT, main chat 353, seen; one difference, fixed** (pl.py, check 723's start in slot G,
  RandSeed 11111111, Right Up K Return Return as main 351; lab `data/w353`): T lights ITEMS (`u04`); **Esc lights TAKE**
  (`u05`, second look T Esc again `u11`); T, M, Esc from the coin list lights MONEY (`u08`), **Esc lights VIEW** (`u09`):
  Esc leaves the one light (menucore.pas MenuHorizontal returns NONE without touching menuChoice; LootTakeMenu's
  'E', NONE ends; read only). **Ours lit POOL** (Esc taken as EXIT's place). Fixed: game.json loot
  `take_esc_keeps_light` (treasure_screen.gd); ours `data/w343/c_t353b` k06-k14 pixel-equal to `u03`-`u11`.
  **Esc and EXIT at the treasure menu, main chat 353, seen; equal** (the same start; `x01`-`x07`): Esc with VIEW lit asks
  THERE IS STILL TREASURE LEFT.  DO YOU WANT TO GO BACK AND CLAIM YOUR TREASURE? with YES lit (`x02`; LootMenu's 'E',
  NONE, read only); y brings the menu back with VIEW lit (`x03`); E asks the same with YES lit (`x04`), y: VIEW lit
  (`x05`); Right does nothing there (`x06`); Esc asks again (`x07`). Ours `data/w343/c_t353c` k06-k12 pixel-equal.
  **POOL, SHARE and an item's TAKE, main chat 354, seen; equal** (pl.py, check 723's start in slot G, RandSeed 11111111,
  Right Up k Return Return; lab `data/w354`): P lights POOL (`v02`); S drops SHARE and the menu reads VIEW TAKE POOL EXIT
  with **EXIT lit** (the light stays at the fourth place, `v03`); T opens ITEMS: TAKE EXIT at once (no coins left;
  `v04`); T takes the first item and the list keeps TAKE lit and its first line lit (`v05`); EXIT lights TAKE (`v06`).
  Second look on a new boot `w01`-`w06`, pixel-identical. Ours `data/w343/c_t354` k06-k11 pixel-equal. VIEW from the
  menu and back (ITEMS SPELLS EXIT; Down doesn't move the party's light at the treasure menu): `y01`-`y06` = `c_t354b`.
  **The wizard-locked door's menu and AREA's CAST, main chat 354, seen; equal** (the same start): LOCKED. BASH PICK
  KNOCK EXIT; Esc and E leave it, Right does nothing, B (the seed's roll) opens it: YOU HAVE FOUND THE TREASURE ROOM
  (`a01`-`a09` = `c_t354d`, outside ours' mini-map). A failed PICK says nothing; CAST's list (ALWYN'S SPELLS IN MEMORY)
  opens on its last spell; Home lights PRAYER, Return casts it at once (ALWYN / IS PRAYING ... TOMAS, timed pages, about
  0.12 s each in the lab's DOSBox; PRAYER leaves the list and the spell above, DISPEL MAGIC, is lit); DISPEL asks CAST
  SPELL ON WHOM; **Esc there does nothing** (twice), E goes back to the list (`b01`-`b10`, `c01`-`c05`, film `film/pr_*`;
  ours `c_t354e` / `c_t354f` / `c_t354h` / `c_t354i` pixel-equal once ours' timed pages end; Up / Down in the list are
  ours' QoL, known-differences). **The armoury's box answered NO** (check 1064's start: Up Return Left Up n): the box
  doesn't ask again when the party walks back in (`z01`-`z10` = `c_t354c`, outside ours' mini-map).
  **After the treasure: the question's Enter, ENCAMP's lights, SEARCH, LOOK, REST, FIX; main chat 355, seen twice; four
  differences, fixed** (pl.py, check 723's start in slot G, RandSeed 11111111, Right Up k Return Return; lab
  `data/w355`; Talonius' Curse menucore.pas MenuHorizontal, camp.pas CampMainMenu / CampAlterMenu / CampFixMenu,
  postcbt.pas LootMenu, eclmenu.pas MenuHorizontalCharacterSelect, read only): (1) **Return at THERE IS STILL TREASURE
  LEFT's YES** (YES lit) goes back to VIEW TAKE POOL SHARE EXIT with VIEW lit (`s05`; the question's MenuHorizontal
  returns the lit word's letter); ours ignored Enter (`c_t355c` k08-k11): game.json loot ask_enter. (2) **Esc from
  ALTER or MAGIC leaves the shared light**: ALTER (opened on ORDER) Esc lights SAVE (`s15`), MAGIC Esc SAVE (`r03`),
  MAGIC with MEMORIZE lit Esc VIEW (`r06`), ALTER with SPEED lit Esc MAGIC (`r10`); ours lit FIX (EXIT's place, Pool's):
  menus esc_keeps_light (Champions' switch). (3) **FIX's rest ends with FIX lit** (`s24`, `r11`; CampFixMenu doesn't
  reset the light; 2 h 05 of rest from 14:52 and from 15:12, ALWYN 42 -> 49, DURGIN 35 -> 42, FAELAR 28 -> 36, GARRET
  70 -> 79, TOMAS 40 -> 41, equal in ours); ours lit SAVE (the REST menu's): menus fix_keeps_light. (4) **Esc from the
  camp leaves its light for the walking menu**: FIX lit, Esc: LOOK lit (`s25`, `r12`); ours lit AREA: menus
  camp_esc_keeps_light (camp_screen.gd). Equal before and after: Enter only at the door's PRESS ENTER page (e, a, Esc do
  nothing, `s07`-`s11`); ENCAMP opens on SAVE; REST (REST TIME 00:00:00) and Esc: SAVE lit, THE PARTY MAKES CAMP gone
  (`s22`-`s23`); SEARCH on / off; LOOK moves the clock 10 minutes at once, Return then takes LOOK again (`s19`-`s20`).
  Ours `data/w343/c_t355d` (k04-k29 = s01-s26) and `c_t355e` (k10-k23 = r01-r14) pixel-equal outside ours' mini-map and
  the camp fire's frame; SEARCH's place line wraps beside the mini-map (known-differences, the place line's width).
  **The adventure menu's CAST list, Esc** (the same start, `p01`-`p11`): CHOOSE SPELL: CAST EXIT (CAST lit), Esc: the
  walking menu lights AREA (`p04`; camp.pas NoncombatCastMenu sets the light to the first word, Esc leaves it); ours lit
  CAST (EXIT's place): menus walk_cast_esc_keeps_light; ours `c_t355g` equal after. VIEW and Esc, SEARCH, LOOK: equal.
  The camp's VIEW and back, MAGIC's DISPLAY and back (`q01`-`q11`): equal; SAVE: ours' save list (QoL) in place of SAVE
  WHICH GAME, so QUIT TO DOS after Esc was not compared.
  **MAGIC's lists, Esc** (the same start, `n01`-`n13`): CAST's list (CHOOSE SPELL: CAST EXIT) and MEMORIZE's (CHOOSE
  SPELL: MEMORIZE NEXT EXIT), Esc: MAGIC's menu with **CAST** lit (`n04`, `n06`; CampMemorizeMenu and NoncombatCastMenu
  light the first word, Esc leaves it); ours lit MEMORIZE / SCRIBE (EXIT's place): menus list_esc_keeps_light. S with no
  scrolls lights SCRIBE; Esc from MAGIC then lights the camp's MAGIC (the third place) and Esc from the camp the walking
  VIEW (`n07`-`n09`), equal. ALWYN / HAS NO COPYABLE SCROLLS shows for game speed x 100 ms in both (PrintCreatureMessage's
  PauseOnly): the lab's shot caught ours' and not the original's (timing, not ruled). Ours `c_t355j`, `c_t355k` equal.
  **MEMORIZE with a spell chosen, MAGIC's REST, SAVE WHICH GAME, a real REST; main chat 356, seen + the routines; three
  differences, fixed** (pl.py, check 723's start in slot G, RandSeed 11111111, Right Up k Return Return e n Return; lab
  `data/w356` a01-a29, b01-b05, c03; Talonius' Curse camp.pas CampMainMenu / CampMagicMenu / CampMemorizeMenu,
  gametime.pas CampRestMenu, saveload.pas SaveGame, menucore.pas YesNoMenu, read only): ALWYN's MEMORIZE, M on FIND
  TRAPS (3 2 -> 3 1), Esc: ALWYN'S SPELLS TO MEMORIZE with EXIT, Return: MEMORIZE THESE SPELLS? YES NO with **NO lit**
  (YesNoMenu), Return takes NO (`a11`-`a15`; equal). (1) **MAGIC's REST keeps the shared light: ADD** (REST's index;
  `a16`), Esc from REST lights MAGIC's REST (`a18`); the camp's REST lights REST (`a23`; CampMainMenu sets the first word,
  CampMagicMenu's R doesn't); ours lit REST: menus first_word_on_open now the list of every site but magic_rest. (2)
  **Enter at REST takes the lit word**: ADD, REST TIME 00:00:05, no rest (`a17`); ours rested: camp_rest
  enter_takes_lit. (3) **SAVE WHICH GAME: A B C ... lights A** (the shared light, SAVE's place; `a20`); ours lit none:
  menus save_letters_lit (camp_screen.gd). Equal: G saves, QUIT TO DOS with NO lit, N: the camp with VIEW lit
  (`a21`-`a22`); REST, H, A (ADD lit, 00:01:00), R: an hour's rest, the camp with **SAVE** lit (REST's place,
  `a23`-`a26`); YES at MEMORIZE THESE SPELLS?, MAGIC's REST shows 00:04:30, R rests at once and MAGIC lights CAST
  (`b01`-`b03`; ALWYN HAS MEMORIZED FIND TRAPS shows for one PauseOnly, not caught: `film/c03`). Ours `data/w343/c_t356f`
  (k14-k28 = a13-a27) pixel-equal outside the camp fire's frame and ours' mini-map, with ours' QoL save list and
  RE-MEMORIZE off (with RE-MEMORIZE on, a spell answered NO still comes back at the next REST: QoL, to Combat).
  **ALTER's SPEED and PICS, and MAGIC's REST with a spell to memorize; main chat 356, seen + the routines; two
  differences, fixed** (the same start; `d01`-`d20`, `b01`-`b05`; Talonius' Curse camp.pas CampSpeedMenu, CampAlterMenu's
  P loop, CampMagicMenu / RestForSpellPrep, read only): (6) **Esc from SPEED or PICS leaves the shared light**: S, S, F
  (FASTER lit), Esc: ALTER with ORDER lit (`d19`), then Esc: the camp's SAVE (`d20`); PICS (PICS ON lit), Esc: ORDER
  (`d15`); SPEED opened on EXIT (S taken at SPEED's place), Esc: SPEED (`d04`); ours lit SPEED every time (EXIT's index,
  Pool's): menus alter_sub_esc_keeps_light. (7) **MAGIC's REST ends with the light at R's place**: YES at MEMORIZE THESE
  SPELLS?, R (00:04:30), R: MAGIC with CAST lit (`b03`), Esc: SAVE (`b04`); ours lit REST (Pool's lab rule): camp_rest
  magic_back_keeps_light. Equal: L and O at ALTER do nothing; GAME SPEED's FASTER / SLOWER and its line. Ours
  `c_t356h` (k10-k29 = d01-d20) and `c_t356j` equal after; ALWYN HAS MEMORIZED FIND TRAPS stays a PauseOnly in ours and
  wasn't caught in the lab's DOSBox (timing, not ruled; a key typed during it is lost in ours: `c_t356i` k18-k19).
  **ALTER's DROP and ICON, MAGIC's CAST on a member; main chat 357, seen + the routines; one difference, fixed** (the
  same start; lab `data/w357` b00-b25, c00-c15; Talonius' Curse camp.pas CampAlterMenu / CampDropMenu, menucore.pas
  YesNoMenu / MenuVertical, read only): (8) **DROP's YES lights ORDER**: D: ALWYN / WILL BE GONE, DROP FROM PARTY? with
  NO lit (`b08`); N: DROP lit (`b09`); Esc does nothing (`b20`), Enter takes NO (`b21`); Y drops ALWYN and ALTER lights
  ORDER (`b23`), Esc then the camp's SAVE (`b24`); ours lit DROP after YES (Pool's) and VIEW after Esc: menus
  drop_yes_lights_first (YesNoMenu asks on the shared light, NO's place first). Equal: ICON opens with SIZE lit (ICON's
  place, `b10`), Esc there asks IS THIS ICON OK? with NO lit (`b11`), D and Esc do nothing, Enter goes back to the
  editor, Y leaves on ORDER (`b18`). The ICON page's frame differs (display; a request to Combat, known-differences).
  MAGIC's CAST (ALWYN, CURE SERIOUS WOUNDS lit at the list's opening, `c06`): CAST SPELL ON WHOM with ALWYN picked
  (`c08`), Esc takes him off and stays (`c09`), Enter (SELECT with no one) back to the list (`c10`), C and Enter cast on
  ALWYN (the list without CURE SERIOUS, PRAYER lit, `c12`); Enter casts PRAYER (`c15`): equal. Up / Down don't move the
  list's light in the original (`c07`, `c13`-`c14`; MenuVertical takes Home / End only): ours' arrows are the kept QoL
  (known-differences). ALWYN IS FULLY HEALED and ALWYN CASTS PRAYER show for a PauseOnly: ours' shots caught them, the
  original's 1.2 s shots didn't (timing, not ruled). Ours `c_t357c`, `c_t357e` equal after.
  **The ICON page's frame; Combat 278, main 357's request, fixed**: the frame shows under the combat palette as the page
  does (its black lines dark grey, its dark grey dots black; `data/w357` b10); ours drew it in the normal colours
  (2,512 px apart). Now icon_editor.gd swaps black and dark grey on the frame cells (game.json icon_editor frame_swap):
  ours `combat_lab/combat278/cu` k13 14 px from b10 (seven frame dots, known-differences), k14 14 px from b11-b13.
  **The seven frame dots; Combat 280, fixed**: they are the frame glyphs' see-through pixels, which show the page's
  black (colour 0), dark grey under the combat palette; ours laid the glyphs over the page's grey, which the swap made
  black. Now black goes under the frame's cells before the glyphs (icon_editor.gd, with frame_swap): ours
  `combat_lab/combat280/cu` k04 **0 px** from b10, and 0 px from b11-b13 above row 24.
  **ICON's lists, the camp after ICON, VIEW's ITEMS, ORDER's Esc; main chat 358, seen + the routines; two differences, fixed** (check
  723's start in slot G, RandSeed 11111111; lab `data/w358` i00-i28, j00-j16, v / w / x / y frames, `crun.sh`; Talonius'
  Curse camp.pas, viewchar.pas, charhlp.pas PrintBottomLine, read only): (9) **the camp's box is empty after the ICON
  page**: YES at IS THIS ICON OK? brings ALTER back without THE PARTY MAKES CAMP... (`j14`; camp.pas redraws the whole
  screen after CustomizePortrait); ours kept the line: fixed for every game (camp_screen.gd, as VIEW's return; Silver's
  §67). Equal: PARTS (HEAD WEAPON EXIT, NEXT PREV KEEP EXIT, the head stepping), 1ST-COLOR (WEAPON BODY HAIR ...) and
  2ND-COLOR (WEAPON BODY FACE ...) with their NEXT and KEEP, SIZE (SMALL KEEP EXIT), every Esc back, Enter at IS THIS
  ICON OK? (NO lit) back to the page (ours `c_t358i`, `c_t358j`: 14 px, the frame's dots above). **VIEW's ITEMS**
  (ALWYN): READY USE TRADE DROP HALVE JOIN EXIT, End steps the lit item, R readies / unreadies it, T: TRADE WITH WHOM?
  SELECT EXIT and Esc there does nothing, D on an unreadied item: YOUR SLING WILL BE GONE FOREVER / DROP IT? YES NO (Esc
  does nothing, N back, Y drops it and lights the next item), Esc from the list: the sheet: equal (ours `c_t358v`-`y`).
  D / H / U on a readied item: MUST BE UNREADIED and CAN'T HALVE THAT for one PauseOnly in both (the original's 1.2 s
  shots missed them; timing, not ruled). Down moves ours' light (the original's End / Home only): the lists' kept QoL
  (known-differences).
  (10) **Esc from ALTER's PARTY ORDER keeps the shared light** (`o00`-`o13`: ORDER, SELECT, PLACE, SELECT again; SELECT
  lit, Esc: ALTER with ORDER lit (`o10`), Esc: the camp's SAVE (`o11`), Esc: AREA (`o12`)); ours lit DROP, VIEW, CAST
  (EXIT's place): ORDER's SELECT stage joins menus alter_sub_esc_keeps_light (camp_screen.gd). Ours `c_t358o` before,
  `c_t358o2` equal after (the fire's frame and ours' mini-map only). Champions the same (champions-changes).
  **VIEW's SPELLS, ITEMS' HALVE and JOIN, the camp's DISPLAY; main chat 359, seen + the routines; one difference, fixed**
  (check 723's start in slot G, RandSeed 11111111; lab `data/w359` a, c, d frames by `crun.sh`; ours `data/w343/c_t359a`,
  `c_t359c`, `c_t359d` / `c_t359d2`; Talonius' Curse camp.pas CampDisplayMenu, read only): (11) **the camp's box is empty
  after DISPLAY** (`d07`-`d08`: MAGIC, DISPLAY, Esc, Esc: no THE PARTY MAKES CAMP...; the routine ends in
  DisplayNoncombatInterface): ours kept the line: fixed for every game (camp_screen.gd). Equal: VIEW's SPELLS (ALWYN's
  and FAELAR's SPELLS IN MEMORY, the lone EXIT; S on DURGIN's ITEMS EXIT does nothing: `a05`-`a16`), and DURGIN's
  arrows (`c10`-`c16`): HALVE on an unreadied 10 ARROWS makes 5 and 5 after it, JOIN folds all three stacks, the readied
  one too, into an unreadied 30 ARROWS; HALVE and JOIN on the LONG BOW do nothing.
  **SCRIBE with scrolls; main chat 360, seen + the routine; one difference, fixed** (the lab start `data/w360/sc360`:
  check 723's party with three scrolls added to the .SWG files: ALWYN an unread cleric scroll, RAISE DEAD / FLAME
  STRIKE / CURSE; DURGIN a read magic-user scroll, MINOR GLOBE OF INVULNERABILITY / CLOUD KILL; FAELAR the cleric
  scroll read; `w360/crun.sh` with `START=`, frames `t00`-`t28`; ours `data/w343/c_t360t` before, `c_t360u` after;
  Talonius' Curse magic.pas AddScrollSpells / AddAllScrollSpells and camp.pas CampScribeMenu, read only): (12) **SCRIBE
  lists every spell on each readable scroll, any class** (`t06` ALWYN the cleric, `t13` DURGIN the fighter, `t21` FAELAR
  the magic-user with the cleric scroll; the list in the scrolls' order, a level line at each change, the light on the
  last row; a cleric reads slot 12's scrolls unread); ours listed the magic-user's spells for a magic-user only (ALWYN
  HAS NO COPYABLE SCROLLS): game.json `scribe_any_class`, and a pick needs a slot of the spell's own class at its level
  (party_member.gd scribable, scribe_refusal). After: the lists 0 px (`k12`, `k13`, `k19`, `k21`, `k27`, `k29`). The
  refusals (YOU ALREADY KNOW THAT SPELL, YOU CAN NOT SCRIBE THAT SPELL.) show for one PauseOnly, gone by the 1.2 s shot:
  the routine's, not filmed. Pool the same (`w360/prun.sh 23 p`: ARN the fighter lists six RESTORATIONs; ours fixed).
  ITEMS' USE on a potion and a wand (`w360/sc360u`, frames `u00`-`u17`): filmed, ours not compared yet.
  **ITEMS' USE on a readied wand; main chat 361, seen + the routines; one difference, fixed** (`w361/crun.sh` with
  `START=w361/sc360u`, frames `w`, `x`, `y`, `z`; ours `data/w343/c_t361y` before, `c_t361y2`, `c_t361z` after; Talonius'
  Curse viewchar.pas ToggleReadyItem / UseItem, magic.pas CastSpell, menucore.pas YesNoMenu, read only): ALWYN the cleric
  can't ready the WAND OF FIREBALLS (READY leaves NO: Wrong Class, a bottom-line note gone by the shot), nor FAELAR with
  shield and sword (hands full); TRADE to FAELAR, the shield unreadied, the wand readied (`y32`). (13) **USE of a readied
  combat-only item outside a fight** (`y33`): THAT ITEM / IS A COMBAT-ONLY ITEM... green on rows 19-20, USE IT? YES NO
  with NO lit; Enter took NO (`y34`), Y spent it (`z34`); READY lit after both. UseItem prints <NAME> / USES AN ITEM and
  the item and pauses first (Curse's short pause, unseen at 1.2 s): Silver's order. Ours asked at once, one yellow line
  at row 21, and Enter did nothing (Pool's): game.json item_use `uses_first`, menus `yes_no_enter` (Curse's YesNoMenu
  loops MenuHorizontal until Y or N, so DROP IT? and IS IT A DEAL? take Enter too). After: 0 px (`k41`, `k42`; `k42`,
  `k43`).
  Equal (ours `c_t361p`, `c_t361q`): End past the ninth item wraps to the first; READY / USE on the readied BANDED MAIL
  (`p15`-`p19`); a readied POTION (lab start `w361/sc361p`: two of check 704's potions appended to ALWYN's .SWG; the
  shield unreadied first, hands full otherwise) is used up by the shot, the sheet after reads MOVEMENT 4 (`q17`, `q21`);
  READY on the second potion (type 84) refuses (Wrong Class: ours' note still up at the shot, P104's kept timing).
- *An item's name* (PrintItemString): arrows and quarrels (types 73, 28) keep no plural with name part 135 as well as
  177 (which word 135 is in Curse: not sure). Ours: the plural rule per game.
- *The fight's panel and the message window* (CombatPrintCreatureInfo, PrintNameString / PrintCreatureMessage): the
  panel redraws on a flag; outside fights no border is drawn before a message (rows 17 or 18 to 22 cleared). Display.
- *Distance* (CalcDistance): the same rule (the target list's save covers 72 entries in Curse: not sure it matters).
- *Hillsfar items* (Curse's MakeItem): the save loader makes Hillsfar holdings into items (a chime, wand and ring with
  charges x 200 or 350, healing potions). Ours: only with a Hillsfar import.
- As Pool: the weapon and armour adjustments (the elf +1, 150 / 399 and +3 for magic armour, the load steps 512 / 768 /
  1024 over the allowance to 9 / 6 / 3), the strength and dexterity tables, the level caps (still the fighter caps and the
  half-elf cleric's 5), the item and effect helpers (over 9 points past 0 kills), the fight helpers, the display helpers,
  bandaging (moved here). Saves and thief skills aren't worked out here in either game; the dual-class test is in
  classcal.
- *Worth a DOSBox look first:* a dual-class human's sweeps in a fight above the old level (Combat's); the overland
  screen. (A ranger 8+ casting: seen, check 833; the record's attack level at a class change: check 834; **an item named
  "of Holding": check 835**, GARRET's readied Shield given name part 186: the original's load stays 1755 (Pool's rule
  would make it 515), and a poked load of 1000 comes back 1755 at the load: no bag in Curse, as ours.)

**cbtacts** (main chat 168; a reading agent's lines, spot-checked: the backstab test and AC)
- *Backstab* (IsBackstab): no armour test (any armour); weapon type 97 joins 7, 8, 35-37 (or none); earlier thief levels
  count while that class is active; **the target must be small** (icon size 1 or less); flanked more than once and
  facing away as Pool (checked in the rebuild). Ours: `_can_backstab` per game.
- *Backstab's AC and damage* (DoAttack / RollAttacks, CalcWeaponDamage): the rear AC less 4 (Pool less 2; checked);
  the multiplier (thief level with earlier levels, less 1) div 4 plus 2. Ours: rear AC + 4 and the earlier levels.
- *The blows* (RollAttacks): an attacker that goes down during its own blows stops at once; the last type-100 missile
  ends the remaining attacks. Ours: both stops for Curse.
- **Seen in DOSBox (Combat Chat 78, twice, Fire Shield's zap on a two-attack attacker at 1 HP):** the attacker that
  goes down during its own attacks loses the rest (one blow, then attacks left 0; Pool kept swinging); the zap's lines
  and "GOES DOWN" print before the blow's own hit line; misses print one "AND MISSES" after the loop, only if nothing
  hit.
- *Facing after a blow* (CombatAttack / MakeAttack): the defender turns only while its blow count is under 2 (Pool 3: the
  known second-striker backstab); each blow resets the 15-round stall clock; type 101 flies like the sling (47).
- *Direction between figures* (DirTowardTarget): a true eight-way compass (straight within 22.5 degrees of an axis,
  else diagonal) where Pool takes the first of eight overlapping wedges: a knight's-move target is north in Pool,
  north-east in Curse. Facing, from-behind, backstab and steps change. Ours: a Curse direction function; the
  opportunity-attack cone keeps the old test.
- **Seen in DOSBox (Combat Chats 75-76, memory read at each blow):** a struck foe's stored facing ends toward its
  first striker since its own turn, while on screen (the facing routine overwrites the "away" value; a foe first
  struck off the view keeps "away"); later blows leave it; a backstab needs the thief's direction to equal that
  facing (three backstabs, three plain blows); the direction routine reads due east as north-east and due west as
  south-west. So "facing away as Pool" above holds only through this facing. The 15-round stall ends as a win (by a
  poke: THE PARTY HAS WON, XP for the dead only, then the treasure). Curse's fight memory: combat records via the
  record's +0x18D, the figures at DS:6D4F + 4 x slot, the round counter DS:75A7, its limit DS:75A8 (Combat's
  `combat75/cmem.py`).
- **Seen in DOSBox (Combat Chat 80; Combat's lab combat80/README.txt section 2):** the first blow on a foe since its own
  turn sets its stored facing away from the striker, and turns it toward him only when the foe is on the view. A hand-aimed
  shot is always on the view (AIM centres on the target), so only a computer-run shooter's far shot (a QUICK member, a
  monster) leaves the foe facing away until its turn (MATHEW on QUICK at 9-10 squares: stored E; MARK's hand shot: W).
  Pool turns it toward on or off the view. Ours for Curse: the turn toward only for a foe on the view.
- *Moving* (CombatMoveCreature): a step costs the terrain's cost x 2 (x 3 diagonally); terrain costs 1 floor, 2 scrub,
  rocks, river bank and the dungeon decoration, 4 water and one ford tile; a step dearer than what is left still moves
  and leaves 0 (not sure). Ours: `step()` per game.
- **Seen in DOSBox (Combat Chat 81, the tavern brawl, cells poked to existing terrain; Combat's lab combat81/README.txt
  section 2): the step dearer than what is left is refused, not "moves and leaves 0".** Table squares (terrain 26) cost
  a double step, river (60-63, a wall in Pool) four; with 2 half-moves left a plain diagonal gave "CAN'T GO THERE" and
  kept the movement (twice), the figure still turning to the key's direction. Pool's dearer step takes none and zeroes
  the movement (GAME.OVR 0x12F0D; our combat.gd's "no moves"). Off the arena's edge: "FLEE: YES NO", YES "<NAME> GOT
  AWAY" (as Pool). Ours for Curse: `step()` per game with Curse's refusal.
- *Free attacks on leaving* (AttacksOfOpportunity): the same rule; the effects 74 and 75 it skips are Spell Failure and
  Dragon Slayer in Curse (Pool's bite-hold and blood-drain), so a hugger or engulfer does take its free attack (likely
  the original's slip). Ours: follow Curse.
- *The computer's spell aim* (PickSpellTarget / SelectSpellTarget): one pick (Pool up to 20) and no test that the area
  catches its own side; the held-already test stays; Dimension Door (83) aims at squares only. Ours: a Curse branch.
- *Target lists* (SelectCombatTargets): a new area code 5 picked one by one against a budget: Faerie Fire (79) the
  caster's level by icon size (1: 1, 2-3: 2, 4: 4); any other code-5 spell 2d4 by level (0-1: 1, 2: 2, 3: 4, more: 8);
  in the multi-pick codes a failed pick ends the picking. Ours: a new aim mode.
- **Seen in DOSBox (Combat Chat 77, six casts in the tavern brawl, the patrons' HD, icon and type poked):** Charm
  Monsters (a 2d4 budget, weights 1 / 2 / 4 / 8 for HD 0-1 / 2 / 3 / 4+) and Faerie Fire (the caster's level, a
  ranger's less 7; weights 1 / 2 / 4 by icon size) pick one target at a time; the picking ends by itself once two or
  more are picked and the total passes the budget; the targets' lines print last pick first; **the last pick always
  saves** (a lone target never takes); icon over 1 or creature type over 1 always saves; EXIT with nothing picked
  loses the spell. Weight 8 and the 2d4 ending seen; weights 2 and 4 rest on the rebuild.
- *Turn undead* (CombatTurnUndead): the same table and dice; the column for levels 9+ counts earlier cleric levels
  (1-8 the current level). Ours: the dual-class levels.
  A paladin has no TURN in either game (Combat Chat 111: ours offered it; seen in DOSBox, fixed).
- *Monsters' holds* (RearClawRake, BiteAndHold / AttackEngulf, AttackClawRake, AttackHug, BiteAndHold): Pool's rake
  (two 2d4 when both claws hit) gone; engulf: both first blows hitting an able target makes it engulfed (effect 13,
  2d4), two 2d8 blows from behind each turn; hug: a roll of 18+ holds, one 2d8 from behind each turn (Pool's grip 3d4);
  either ends when a side drops. Ours: Curse's powers.
- *Beholder's eyes* (Curse's AttackEyeRays): up to 4 a turn at the target in line, each once: range 2 disintegrate (save
  3), 3 stone (save 1), 4 death (save 0), 5 2d8+1, beyond: Fear, Slow, Sleep. Ours: a new power.
- *The aim menu* (CombatAimMenu, ManualAimCursor): the arrows go straight into the cursor; square-only spells hide
  TARGET. Missiles: 100 flies like arrows, 98 and 101 as the sling's stone.
- As Pool: the target, round start, movement, attack rate, sweep (the same rule), FLEE's attempt, range penalty,
  guarding, cure and turn targets, casting in a fight, the attack-ally check, the aim list.

**combatst** (main chat 168; the arena and the setup only: rounds, morale and the end are elsewhere)
- *The fight's setup* (CombatStart): **no morale cap at 100** (Pool's clamp, checked: ours added it in chat 167 for
  Pool); the cloudkill list reset; each figure's condition-22 effects fire after condition 8; the stall counter starts.
  Ours: the cap Pool's only.
- *The wilderness arena* (TerrainClassOf, BuildWildernessArena): the terrain class from a 21-entry table by the
  overland place (a script cell). River (PlaceRiver, PlotFord): the same 35% / 75% and start column; bank and water rolled
  each row; a ford on 1 in 20 rows (two cells); no forced ford. Trees (PlaceTrees): none for class bit 0x80; density 10%,
  bit 2 -5, 4 -2, 0x40 +5, 8 +10; a second roll picks one- or two-cell trees. Scatter (ScatterFeatures): a weight from 50
  by class bits (0x10 +10, 0x20 +30, 0x40 +20, 4 -10, 2 -20, 0x80 -50) whose band picks five d100 chances for five
  feature groups. Ours: `battlefield.gd`'s wilderness per game.
- *The dungeon arena* (Pool's SprinkleRareFeatures gone; Curse's DecorateCell): in an enclosed cell whose event has bit
  0x40, six middle floor spots become terrain 26 on 1 in 2, each spot beside one 27 on 9 in 10 (both cost 2); one corner
  tile 7 where Pool has 3. Ours: the dungeon build per game.
- As Pool: the dungeon arena otherwise, the walls, the tile set (6 random tiles, not 5), placement (`placement.gd` as
  Pool).
- *Worth a DOSBox look first:* (a short-of-movement step into a cost-2 or -4 square: seen, Combat Chat 81, refused with
  CAN'T GO THERE; built main chat 193); a thief in chain mail backstabbing
  an orc and not a troll; a monster's fireball beside its own side; a knight's-move facing; items 97, 98, 100, 101's
  names; a hugger beside a fleeing member.

**magic** (main chat 169, 2026-11-30; a reading agent's lines, spot-checked: Magic Missile, Lightning Bolt)
- *Who can cast what* (- / ClassCanCastSpell, GenerateSpellList): a new gate on the memorised, known and learnable
  lists: cleric spells need Wisdom 9+ and a cleric level or paladin 9+; druid spells Wisdom 9+ and ranger 7+;
  magic-user spells Intelligence 9+; a human in body armour can't cast magic-user spells in a fight unless ranger 9+;
  earlier (dual-class) levels count where the old class is active; special-list spells are never offered. Ours: new.
- **Seen in DOSBox (Combat Chats 75-76):** a human with the body-armour slot filled gets nothing from CAST in a fight
  (an elf does), **but on QUICK with Magic On (Alt-M, DS:75F4) he still casts his memorised spells** (twice: the
  computer's pick skips the class test); a single-class magic-user can't ready armour (WRONG CLASS). *Display:* every
  cast, the computer's too, shows "<NAME> CASTS A SPELL" in the box before SPELL:<name> on row 23 (Pool's computer
  casts don't, Combat Chat 70).
- **Combat Chat 90 (curse_combat_notes 4.7, lab combat90/README section 5; DOSBox, Tilverton's patrol, save fs/s2):**
  the AI's pick (combatai.pas SelectSpellToCast, DecideCastSpell, cbtacts.pas CastSpellCombat) never asks
  ClassCanCastSpell, whose armour test only the menu's list uses. A pure human magic-user can't READY body armour
  (PHILIPPE's Banded Mail refused silently, twice); armour marked readied in the record (+52 = 1) loads but isn't worn
  (AC 7, CAST still offered); a QUICK magic-user's cast empties the first slot holding the spell (Magic Missile in slots
  0 and 1: [15,15] to [0,15] to [0,0]). So 4.7 matters only for a dual-class human whose earlier class wears armour
  (not set up: no such character in the lab's saves).
- *Miscast* (CastSpellNC / CastSpell): a caster under effect 74 (Spell Failure) fails half its casts (1d2 = 1,
  "miscasts"), and the spell is neither run nor used up; outside a fight the refusal reads "can't be cast here..."
  (Pool: "is a combat-only spell..."). Ours: new.
- *Spell menus* (AddSpellToList, GenerateSpellList, SpellSelection): sorted by level, a repeat shown as "NAME (n)"; 84
  memorised slots; the book and learn lists cover spells 1-100, so Pool's slip leaving Restoration out of the book is
  gone; scrolls keep the old line. Ours: the sort and the counts per game.
- *Magic Missile* (MagicMissileHandler / SpellMagicMissile): the caster level plus 1 is halved, so (level + 1) div 2
  missiles of 1d4 + 1: level 1 fires one (Pool: none; checked in the rebuild). Ours: per game.
- *Enlarge* (EnlargeHandler / SpellEnlarge): levels 7, 8, 9 give Strength 19, 20, 21, levels 10-11 give 22, the rest
  18 (Pool kept a stale percentile); it takes only when it beats the target's own Strength, else "is unaffected".
  Ours: the levels and the test.
- *Strength* (StrengthHandler / SpellStrength): paladins and rangers turn points over 18 into percentile too (10 a
  point, cap 100); it takes only when it beats the current Strength; earlier levels count for the die. Giant Strength
  gets its own effect 146 (the same 21, 1d4 x 10 + 40). Friends keeps its 2d4 in the effect and works Charisma out
  again (Pool added it, cap 25). Ours: change; stacking with Strength.
- *Mirror Image* (MirrorImageHandler / SpellMirrorImage): 1d4 images in the strength byte's high half, the caster
  level in the low half (so Dispel reads a real level). Ours: the image count moves.
- *Lightning Bolt* (LightningBoltHandler, LightningPath / SpellLightningBolt, LightningAttackAt): the bolt runs 7
  squares past the aim (Pool 8; checked in the rebuild); it skips the figure it has just hit; walls bounce it only on
  3D maps; each step costs its own distance (Pool took off the running total, so bolts stopped short). Javelin and the
  bounce surcharge as Pool. Ours: `_bolt`'s reach and budget per game.
- *Dispel Magic* (DispelMagicHandler / SpellDispelMagic): after the effects (the same chance, the same slip of always
  testing target 1) it tries each Stinking Cloud or Cloudkill in the 3x3 round the aim against its caster's magic-user
  level: a success ends it, a failure marks it untried again (three of Cloudkill's nine squares can't be matched: a
  slip). Ours: new.
- *Remove Curse* (RemoveCurseSpell / SpellRemoveCurse; also spell 89): with no Bestow Curse it unreadies the first
  cursed item instead of clearing the curse; when that item carries an effect (its third spell byte over 0x7F) the
  effect goes and the six abilities are worked out again ("has an item un-cursed"). Ours: change (camp and temple).
- *Stinking Cloud* (SpellStinkingCloud): a figure in several of its four squares is caught once. *Haste / Slow*: no
  longer reruns the targets' movement and attack rate at once. *Hold* (SpellHold): also Hold Monster (94); large and
  non-person targets get no free save against 94. Ours: check each.
- *New cleric and druid spells*: Cure / Cause Serious 2d8 + 1 (58 / 66); Cure / Cause Critical 3d8 + 3 (71 / 72);
  Flame Strike 6d8 fire (74); Neutralize Poison (67: poison and both Slow Poisons go, 0 HP becomes 1); Raise Dead (75:
  dead or animated, not an elf, Constitution over 0; loses 1 Constitution, up at 1 HP); Slay Living (76: save or die,
  2d8 + 1 on a save); Sticks to Snakes (70: targets under level 6); Dispel Evil (73, effect 4 on the caster); Entangle
  (78: not on 3D maps; its duration read past the table's end, a slip). Ours: all new.
- **Seen in DOSBox (Combat Chat 78):** Entangle in a 3D-view area does nothing and is spent silently (two casts in
  Tilverton's tavern). Sticks to Snakes (seen once): effect 3, strength = the caster's level less the target's attacks,
  taken at the cast and at each of its turns; each such turn "IS FIGHTING WITH SNAKES" and ends with no blow; the
  effect goes on the turn its strength isn't over the attacks (that turn lost too).
- *New magic-user spells*: Charm Monsters (81) and Faerie Fire (79: the last target in the list always saves, a slip);
  Confusion (82, up to 2d8 targets); Dimension Door (83: breaks a grabber's hold first); Fear (84: a cone 3 x 6, those
  failing flee); Fire Shield (85, hot or cold); Fumble (86: a failed save fumbles, a made one slows); Ice Storm (87,
  3d10 cold); Minor Globe (88); Invisibility to Animals (80); spell 77; Cloudkill (91, 3x3); Cone of Cold (92: 2 rays,
  reach (level + 1) div 2, level d4 + level); Feeblemind (93: the save shifted by class, cleric -1, magic-user +4,
  others +2). Ours: all new.
- **Seen in DOSBox (Combat Chat 79, the tavern brawl and the royal guards; Combat's lab combat79/README.txt sections 2-4):**
  **Confusion (82)**: each confused turn d100: 1-10 runs away ("IS FORCED TO FLEE", effect 142 for 10, flees that turn),
  11-60 "is confused" (turn lost), 61-80 "goes berserk" (137 for 1 round: joins the side opposite its nearest figure and
  strikes it; its name drawn in the other side's colour), 81-100 "is enraged" (acts normally); then a spell save at -2
  ends it; duration 2 + caster level. **Fumble (86)**: one target, range the caster's level; a failed spell save gives 27
  "is clumsy" (helpless), a made one 42 "is slowed", then the common resolve rolls a second save: made "is unaffected",
  failed 27 (strength the caster's level). **Fire Shield (85)**: Hot is 50 + 143 ("is protected"), Cold 54 + 143 (no
  line); Hot doubles fire damage on a failed save, Cold doubles cold damage (seen with Ice Storm, no save); +2 to saves
  vs the other element (code). Ours for Curse: as seen.
- *Ids reused*: Keoghtom's Ointment (58) and the Manual of Bodily Health (67) give their numbers to the new spells;
  ids 95-100 are new item and monster powers (immunities, a 6d6 cone at full damage only to creature type 18, a 2d4 +
  2 self-heal, Bestow Curse as 100). Ours: the tables per game.
- *Monster powers here* (DragonBreathHandler / the breath, gaze and spit routines): the lightning breath (88) as Pool;
  new fire cone 3 x 9 and acid cone 1 x 6 (three a fight, the monster's HP in damage, half on a breath save; the acid
  only when every target is a foe); spit acid (30%, within 6); a close fire breath (50%, 7 damage); thrown lightning
  (the first 4 rounds, 16d6, 10 squares); a petrifying gaze (an item with name id 118 turns it back) and a paralysing
  gaze (60 turns). Ours: new.
- **Seen in DOSBox (Combat Chat 82, the hooded medusa (MON4 39, power 83) in place of Tilverton's royal guard by
  main's `fx/mkmon.py`; Combat's lab combat82/README.txt section 2b, frames l6_14, l6_27; a second look by memory):**
  at each medusa's turn "HOODED MEDUSA GAZES..." with an icon flying to the target, before its move and blows; a
  failed save (saves[1]) "TRAVIS IS STONED", "MARK IS STONED": the skull icon, HP 0, out of the fight; a made save
  prints nothing. As the rebuild (a readied mirror item turning it back: not tried). Ours for Curse: as seen.
- **Seen in DOSBox (Combat Chat 83, `mkmon.py` monsters in Tilverton's guards' fight; Combat's lab combat83/README.txt
  section 2a-c):** **the hug (96)**: a hit with a roll of 18+ prints "OWL BEAR / HUGS <NAME>" (rows 12-13) at once and
  the bear's other blows go on; the victim is IMMOBILE (58: no MOVE on its menu, it still strikes), the bear's 144 makes
  its next turn one 2d8 blow on it; two huggers on one victim seen. **Engulf (57)**: both first blows hitting, "SHAMBLING
  MOUND / ENGULFS <NAME>", the victim held (58) with engulfed (13, a 2d4 count; suffocation not reached), the hold gone
  when the victim falls. **The close fire breath (131)**: adjacent, about half its turns: "HELL HOUND / BREATHES FIRE",
  "<NAME> TAKES 7 POINTS OF DAMAGE FROM FIRE" (3 on a save), and its turn ends. As the rebuild. Ours for Curse: as seen.
- **Seen in DOSBox (Combat Chat 84; Combat's lab combat84/README.txt section 2):** **the eye rays (87)**: up to four a
  turn, chosen by the distance to the target: disintegrate (2), stone (3), death (4), wound 2d8+1 (5), else the spells
  Fear, Slow, Sleep (as CASTS A SPELL, SPELL:<name>); seen "FIRES A STONE / TO FLESH RAY" / "IS STONED", "FIRES A DEATH
  / RAY" / "IS KILLED", "WOUNDS YOU" / "TAKES 5 POINTS OF DAMAGE FROM MAGIC", "FIRES A / DISINTEGRATE RAY" (saved: no
  line), rows 10-12. **The acid breath (90)**: "BLACK DRAGON / BREATHES ACID", then each target "TAKES <the dragon's
  max HP> POINTS / OF DAMAGE" (48; half on a save), with no "FROM ACID" (the fire breath's says "FROM FIRE"). As the
  rebuild. Ours for Curse: as seen.
- **Seen in DOSBox (Combat Chat 87; Combat's arena lab and the curse Inbox):** **the dracolich's fire breath (128)**:
  "DRACOLICH / BREATHES FIRE", then each figure in its cone (other dracolichs too) "<NAME> / TAKES n POINTS / OF
  DAMAGE", n the dracolich's full HP, half on a save, with no "FROM" (as the acid breath's); **its touch**: IS PARALYZED
  (effect 52) and damage FROM COLD. Ours for Curse: as seen.
- **Seen in DOSBox (Combat Chat 88; Combat's combat88/README.txt section 3, frames s88a_4, s88b_*):** **the
  dracolich's paralysing gaze (126) never fires**: its handler asks the computer's pick for spell 36, which is marked
  "targets a friend", so no target is set and the handler exits (code, START.EXE's spell table, DOSBox); the Lead ruled
  2026-12-02 07:30: as the original. Ours for Curse: no gaze. **The giant slug's acid spit (86)** (MON3 30 in
  Tilverton's patrol): at the start of the slug's turn, a target within 6: "GIANT SLUG / SPITS ACID", "<NAME> TAKES n
  POINTS OF DAMAGE FROM MAGIC" (n the slug's maximum HP, half on a save; 5 spits of 15 hit), else "SPITS ACID AND
  MISSES"; its blows follow in the same turn. As the rebuild. Ours for Curse: as seen. The engulf's suffocation (the
  count ticks at the victim's own turn start; at 0, "SUFFOCATES") is still not reached. **The owl bear's hug**
  (Combat Chat 90, *code*, Talonius' Curse v1.3, read only; then seen in DOSBox: original-bugs C9, kept): power 96 (AttackHug, a hit roll of
  18+) gives the victim 58 (immobile) and the bear 144 (BiteAndHold's 2d8 squeeze); 144 is in the morale check's strip
  list (13, 58, 139, 144), so at the bear's next turn the hold ends and the squeeze never comes, as the engulf's (C8);
  users: OWL BEAR (MON5 55; ECL5.51, 5.53), SHAMBLING MOUND and BIT O' MOANDER (MON3 25, 26). Ours: as C8 and C9.
- As Pool: Bless, Curse, the light cures and causes, the detections, protections and resists, Burning Hands, Charm
  Person, Reduce, Shield, Shocking Grasp, Sleep, Silence, Slow Poison, Snake Charm, Spiritual Hammer, Invisibility,
  Knock, Ray of Enfeeblement, Animate Dead (also 90), blindness and disease, Prayer, Bestow Curse, Blink, Fireball,
  Restoration, potions, wands, dust, range, duration, the spell's resolution and the camp's target menu.
- *Worth a DOSBox look first* (main chat 171: the tavern brawl offers no CAST; a save before a real fight needed; a level-1
  magic-user is made by +0x10E, +0xE5 and the experience +0x127, `data/c171/mm/mk.py`): Magic Missile at level 1; Lightning Bolt's length and a wall's bounce; Remove Curse
  unreadying the item; Enlarge at level 7+; a Spell Failure miscast (the spell kept?); Faerie Fire's last target.
- **Seen in DOSBox twice (main chat 172): Magic Missile at level 1 fires one missile.** The fight save: lab
  `data/c172/fs/` (`mk2.py`: Tilverton 5,10 E, PHILIPPE magic-user 1 with Magic Missile memorized at +0x1E, ECL 4C06 = 1
  and 4C05 = 1, so a patrol stops the party within a few steps; NO to "SURRENDER?" starts the royal guards' fight;
  `topatrol.sh`). PHILIPPE's CAST on a ROYAL GUARD in reach: "ROYAL GUARD TAKES 5 POINTS OF DAMAGE FROM MAGIC", one
  message; the second fight: "TAKES 3", the guard 14 -> 11 on AIM's sheet. Pool's level 1 does nothing (original-bugs 1);
  Curse's is the rule. Also seen once each: a spell aborted at the AIM prompt (EXIT, ABORT SPELL? YES) is lost from
  memory and ends the caster's turn (as Pool); CAST shows only with a spell in memory; AIM's NEXT steps onto foes out of
  range too, their sheet shown with no TARGET.

**effhndlr** (main chat 169, 2026-11-30; a reading agent's lines, spot-checked: magic resistance, Blink)
- *The effect numbers* (InitEffectHandlers): Pool's meaning -> Curse's: 3 undead-slayer weapon -> Sticks to Snakes; 4
  / 7 the Manual's training -> Dispel Evil / Faerie Fire; 13 Reduce (nothing) -> engulfed; 27 Feather Fall (nothing)
  -> helpless; 35 the allies' Prayer -> Confusion; 50 rot stops healing -> fire-vulnerable; 54 the dragon's aura ->
  cold-vulnerable; 57 mummy rot -> the engulf attack; 60, 63 (nothing) -> weapon resistance, Minor Globe; 68 the
  ghoul's paralysis -> Feeblemind; 69 the drider's -> invisible to animals; 73 the rear-claw rake -> immune to breath
  (the rake moves to 139); 74 bite-and-hold -> Spell Failure (the hold moves to 144); 75 blood drain -> Dragon Slayer;
  76 -> bane weapon; 77 -> berserk; 81 dragon fear -> half damage; 82 mummy fear -> fire and cold resistance; 83
  petrifying gaze -> the aimed gaze; 84 charm gaze -> absorbs electricity; 85 / 86 drain one / two levels -> resists
  piercing / the acid spit; 87 rot touch -> eye rays; 90 Constitution against poison -> acid breath; 91 immune to
  Magic Missile -> Cloudkill's clean-up; 96 silver or magic weapons only -> the hug attack; 103 gaseous escape -> +1d6
  fire; 122 oil against mummies -> a paralysing touch; 123 silver halves -> a cold touch; 126 the gaze blocked by a
  mirror -> a paralysing gaze; 128-139 (Pool's ready-item slots and item handlers) -> fire breaths, immunities,
  banished by one weapon, the ranger's damage, entangle, confused berserk, lasting invisibility, the rake; new 140-146
  (recently healed, recently cured, fear, zaps the attacker, bite-and-hold, Dispel Evil's touch, Giant Strength). The
  same meaning under a new name: 15, 18, 26, 41, 42, 47, 48, 56, 62, 64-67, 70-72, 78, 94, 98, 104-121, 124, 125.
  Ours: the handler table keyed by game (content), not Pool's numbers fixed in `special_affects.gd`.
- *Magic resistance turned round* (MagicResistance): Curse's chance is the base plus 5 x (11 - caster level), Pool's
  the base less it (checked in the rebuild): a low-level caster is resisted more (base 50 against level 6: 75%); the
  byte wraps at high levels (the base-15 kind always resists level 15+). Ours: Curse's rule with the wrap.
- *Racial bonuses by flags, not names* (EffDwarfThac0 / EffDwarfHitBonus and the gnome's, the dwarf's and gnome's AC):
  +1 to hit when the target's type flags have the gnome or dwarf bit; -4 to be hit by a large (icon size 2) attacker
  of the listed types, whatever its name. Ours: drop the name lists for Curse; read the flags.
- *No Constitution bonus against poison* (90 gone): Curse's creation gives dwarves and halflings only the effect for
  saves 2 and 4. Ours: no 0x5A for Curse's characters (**done, main chat 181**: content/curse/game.json racial_effects,
  from Talonius' Curse chargen.pas; seen in the lab's saved records: a dwarf's .FX holds 97, 26, 47).
- *Blink turned round* (EffBlinking): the blinker can't be struck while its initiative is 0 (Pool: above 0; checked in
  the rebuild). Ours: depends on what 0 means in Curse's round.
- *Invisibility* (EffInvisible): the -4 to hit only against an attacker without See Invisible (24); Pool always.
- *Mirror Image* (EffMirrorImage): the absorb die is 1d(the byte div 16 + 1), but each absorbed spell takes 1 off the
  whole byte (images high, level low) and it ends only at 0: 3 images at level 9 can absorb up to 57 spells (likely a
  slip). Ours: follow Curse.
- *Empty handlers*: Enlarge's and Strength's (12, 38) and Friends' (14) do nothing in Curse (the spells set the score
  themselves, magic above). Ours: apply them where Curse does.
- *Animate Dead's end*: the restored attack level adds the earlier fighter levels while that class is active.
  *Spiritual Hammer*: its special byte 0xA0; Curse readies it on a temporary copy, so it still arrives unreadied.
- *Items' effects* (Pool's ready-item, Gauntlets, aligned weapon, Boulder, hammer-gone handlers / one override
  handler): readying adds the item's effect for good at strength 255 (Pool 12), its handler on removal set, run only
  outside a fight (Pool always); no Gauntlets-to-18/00, aligned-weapon damage or "must have Giant Strength" here.
  Ours: find Curse's rules for those items before porting.
- *Gone from this unit*: the undead slayer, the Manual's training, rot, ghoul and drider paralysis, blood drain,
  bite-hold, the dragon's aura and fear, mummy fear, the gazes, level drain, Magic Missile immunity, silver-only,
  gaseous escape: level drain, rot, the vampire's gaze and gaseous escape are handled elsewhere or gone (to find).
- *New spell effects*: Faerie Fire adds 2 to both stored AC values (cap 60; higher is better AC, so its target is
  struck more easily); Confusion rolls d100 a round (1-10 flees, fear for 10; 11-60 confused, its turn ends; 61-80
  berserk for 1; 81-100 "is enraged", nothing), a spell save at -2 ends it; Feeblemind sets Intelligence and Wisdom 7
  and in a fight stops casting; Minor Globe stops spells under level 4; Dispel Evil -7 to hit for evil-flagged
  attackers, its touch dispels one unless it saves; Sticks to Snakes spends its strength by the snakes' attacks and
  ends the victim's turn; Entangle sets movement 0; Spell Failure does nothing here.
- *New damage powers*: Dragon Slayer against type 3 (1d12 x 3 + 4 + Strength's damage, +2 to hit); the bane weapon +3
  / +3 against type 8; the ranger + ranger level against flagged foes (Ours: effect 134 against type-flag bit 3: bugbears, ettins,
  trolls, ogres; seen in DOSBox, Combat Chat 111); +1d6 fire unless immune (20, 54, 61); a cold
  touch 2d8; zaps an adjacent attacker for double its damage; absorbs electricity: healed a flat 8 (a d8 is rolled and
  dropped; no cap).
- *New defences*: weapon resistance (none from plain weapons, half from +1 and +2); half damage always; fire and cold
  negated on a save when the spell allows one, else halved; piercing class 1 weapons do 1; immune to breath, magic,
  debilitation, electricity; banished outright by one named weapon.
- *New vulnerabilities*: fire-vulnerable +2 to saves against cold and double fire damage on a failed save;
  cold-vulnerable +2 against fire and double cold damage while a save-game flag is 0, whatever the save.
- *New conditions*: engulfed counts down and kills ("Suffocates") at 0; the paralysing touch holds for good unless it
  saves (no elf exemption, unlike Pool's ghoul); berserk and confused berserk attack the first neighbour and join the
  other side; fear's end clears charm and turned; recently cured resets a paladin's Cure Disease uses to (level - 1)
  div 5 + 1; 27 (helpless) ends the figure's turn like 31 and 51-53.
- As Pool (renamed or rewritten, about 50 handlers): Bless, Curse, Protection from Evil / Good, the resists, Charm,
  Shield, Silence, Slow Poison, the stinking cough, blindness, disease, Bestow Curse, Haste, Slow, Protection from
  Normal Missiles, Prayer, the troll's, regeneration, the poison attacks, paralysing hits, the dust, camouflage, ring
  invisibility, the delayed revival, the touches, displacement, the halving and immunity handlers, fighting on at 0,
  the elf's and half-elf's resistance, holy water, magic weapons needed, the boulder dodge, the acid spit.
- *Worth a DOSBox look first:* magic resistance against a low- and a high-level caster; Mirror Image's count; Blink at
  initiative 0; Faerie Fire's target struck more easily; cold-vulnerable ignoring the save; a dwarf's poison save
  without the Constitution bonus.

**eclmenu** (main chat 169, 2026-11-30; a reading agent's lines, spot-checked: the banks, the skip's CLOCK)
- *The script memory's banks* (GbvmZone, ReadGbvm, WriteGbvm, LoadEclScript): flags 0x4B00-0x4EFF (Pool
  0x4900-0x4CFF), the character bank 0x7C00-0x7FFF (Pool 0x6B00-0x6EFF), the third bank 0x7A00-0x7BFF (Pool
  0x9700-0x98FF), the script 0x8000-0x9DFF (Pool 0x9900-0xB6FF; checked in the rebuild); the name cell 0x7C00; the sky
  redraws on writes to 0x4BFD / 0x4BFE. Ours: `ecl_vm.gd`'s ranges and load address from the game (a table per game,
  as `tools/ecl.py` finds the load address).
- *Writing the 3D-view flag* (WriteGbvm): a changed value written to 0x4BE6 switches the screen between the overland
  (0) and the 3D view. Ours: new.
- *New character reads* (SpecialReadZ1): Intelligence (+0x15), race (+0x72), class (+0x73), gender (+0xD6), the
  magic-user level with earlier levels while active (+0xC9) and bit 0 of a per-character script flag (+0xE4); the
  status read (+0x100) gives 0 once after a failed lookup. Ours: those reads for Curse.
- *Skipping a command under an IF* (SkipEclCmd): SETUP MONSTER skipped as 3 operands (Pool 2: Pool's mismatch, both
  run it with 3), FIND SPECIAL and DESTROY ITEMS as 1; **CLOCK still skipped as 1** though it runs with 2 (checked in
  the rebuild): a skipped CLOCK would desync. Curse's two CLOCKs follow a GOTO, not an IF (main chat 169), so it never
  shows. Ours: skip by the full decode, as now.
- *A monster's figure off the 3D view* (DisplayMonster): Pool draws the sprite at distance 2 outdoors; Curse draws
  nothing off the 3D view and redraws the map. "Loading...Please Wait" is light green (Pool white). Ours: no figure
  off the 3D view for Curse.
- As Pool: the fight-alone clone, the packed text, comparisons, the GOSUB stack, the operands, sight distance, the
  party's movement extremes, ROB's items and coins, the Charisma table, the NPC, status, side and quick-fight writes,
  the wall sets, the position and facing writes, the member pick; Curse also guards writing an empty string.
- *Worth a DOSBox look first:* a script writing 0x4BE6 inside an area (does the screen flip? main chat 171: only the
  overland scripts write it, ECL1 blocks 80-82, behind story events or city entries); a SETUP MONSTER outside
  a 3D area (no figure).

**viewchar** (main chat 169; a reading agent's lines, spot-checked: lay on hands, the scroll read)
- *The VIEW menu* (ViewCharMenu): no "VIEW:" prompt; a paladin gets HEAL and CURE before EXIT; the spell check covers
  84 memorised slots (Pool 21). Ours: per game.
- *Lay on hands* (- / CanHeal, PaladinLayOnHands): a paladin (or a dual-class one whose paladin levels are active),
  OK, outside a fight, not healed within a day: "Heal whom?", the member gains 2 HP a paladin level ("<name> feels
  better", or "is unaffected"), then a 1,440-minute timer (checked in the rebuild). Ours: new.
- *Cure disease* (- / CanCure, PaladinCureDisease): the same tests and a use left; "Cure whom?"; a member not diseased
  gets "is not diseased" and "cure anyway:" yes / no; six disease effects go, a use is spent, "<name> is cured"; a
  7-day timer refills the uses to (paladin level - 1) div 5 + 1 (1 at creation). Ours: new.
- *The sheet* (DisplayChar): no portrait; LEVEL shows a dual-class character's earlier class as old / new levels once
  active; a shared frame routine. Ours: per game.
- *Spell lists' titles* (SpellMenu): "Spells in Grimoire" (Pool "in Spell Book"), "to Choose" ("to choose from"), "to
  Memorize" ("to be memorized"), "to Scribe" ("to be scribed"); the frame differs by place. Ours: Curse's words.
- *Reading a scroll* (UseItem): cast only by a magic-user or cleric (current or earlier class); else a thief over
  level 9 on 1d100 <= 75 (checked in the rebuild), anyone else "oops!" and nothing; Pool's lowering of spell numbers
  over 56 by 23 is gone. Ours: the class test and the thief's roll for Curse.
- *A readied item's power* (ToggleItemEffect, ToggleReadyItem): Curse sorts by the special byte's low 7 bits: 0 the
  effect handler; 1 doubles magic-user slots of levels 1-3 (unreadied: the slots rebuilt, extra memorised spells
  forgotten); 2 and 10 Dexterity (2 with thief skills), 11 thief skills; 4 alignment-bound (a wrong owner can't keep
  it readied and takes the effect div 16 as magic damage); 5 Strength; 6 Constitution and Charisma; 8 the ability the
  effect names; 12 Intelligence; 13 Strength and Intelligence; 9 ends Spiritual Hammer when unreadied. Ours: new for
  Curse's items.
- *An item's raw fields* (ViewItemDetail): V on the item menu (not on the bar) shows the record's fields; likely a
  developer screen. *Coin menus*: "Select type of coin " gains SELECT before EXIT. Ours: SELECT for Curse; V left out
  unless DOSBox shows it.
- As Pool: the ability column, money rows, LEVEL / EXP, the AC / HP / THAC0 / damage / encumbrance / movement block
  (haste and slow still swapped), weapon, armour and status rows, Home / End, the item menu's words and tests, the
  carrying limit, identify, sell, join, halve, trade and the scribe warning.
- **Seen in DOSBox (main chat 169):** MATHEW (paladin 5, no items) in VIEW: the bar TRADE DROP HEAL CURE EXIT, no
  prompt, no portrait; HEAL on a member at full HP, then HEAL is gone from the bar (the day's timer starts even when
  "unaffected", as the rebuild).
- *Worth a DOSBox look first:* a fighter reading a magic-user scroll ("oops!", the scroll readied). Seen main chat 199
  (p106a1 camp, GARRET's unreadied SCROLL, film frames g055-g060): USE shows MUST BE READIED on the bottom row, then the
  item menu with READY lit (ours the same since this run). GARRET's two SCROLLs readied and used: each is an effect item
  (UseItem's "uses an item" path, not ItemReadable), gone after USE, HALVE added, READY lit, as ours; ours shows GARRET /
  USES AN ITEM / SCROLL for its pause, the original's screen at 0.4 s was already the list (the film started late:
  the pause's length not seen; needs a scroll from a fresh load). "oops!" on a fighter: seen in main chats 170 and 200 (below). V on the camp item menu: does nothing in the original (main chat 199).
  **Seen in DOSBox, main chat 200** (lab data/c200/use, oops; films at 60 fps): (a) USE on GARRET's SCROLL (an effect
  item) at speed 4: GARRET / USES AN ITEM / SCROLL typed in 3 frames, held 5 frames (83 ms), the inside cleared, the
  list; the second SCROLL at speed 9: held 12 frames (200 ms). The rebuild's PauseOnly is game speed x 100 ms: the
  lab's DOSBox runs it at about a fifth (main chat 189's ADD notes saw "about 0.1 s" at speed 4 too). Ours now times
  Curse's USE by the rebuild (game.json item_use: the words typed x 3 ms, then x 100 ms; Pool's 1.4 s was used before);
  the DOSBox pace is a question for the Lead (board). (b) "oops!": DURGIN (fighter 8 / thief 9; the lab's start
  data/c200/oops/sB, NESSA's MU SCROLL WITH 2 SPELLS copied into his .SWG): USE opens DURGIN'S SPELLS ON SCROLL (the
  lit spell an inverse block over its name), CAST prints DURGIN / OOPS! on rows 18-19 over the page (the spell
  unlit, CAST lit), then the item list, the scroll whole. Ours said OOPS! at USE (Pool's order) and lit the scroll's
  spell in white text: both fixed (game.json item_use oops_at_cast; frames compared, equal).
- **Seen in DOSBox twice (main chat 170):** MATHEW (paladin 5, no cleric spells yet) with a readied "MU SCROLL WITH 3
  SPELLS" (Fireball, Detect Invisibility, Reduce: a record given in CHRDATH1.SWG, where Curse's saves keep a member's
  items): USE lists "SPELLS ON SCROLL"; CAST on Detect Invisibility shows "MATHEW / OOPS!" briefly in the message rows
  and returns to the items page with all three spells still on the scroll (nothing spent), both times.

**classcal** (main chat 169; a reading agent's lines, spot-checked: the class change's ability test, the Wisdom slots)
- *Changing class, new* (- / ChangeClass, QualifiesForClass, IsHuman, FirstEarlierClass): HUMAN CHANGE CLASS (H) on
  the party menu, shown only with a training hall set (or free training) and no earlier class yet: once a character.
  The list holds the race's classes that differ from the current one, where every ability the current class needs at
  9+ is 15+ and every one the new class needs at 9+ is 17+ (permanent scores; checked in the rebuild), and the
  alignment fits; none: "<name> doesn't qualify." On a pick: XP 0, attacks 2, the old level kept as the earlier level
  and the highest level noted; level 1 in the new class (a cleric one first-level slot; a magic-user one slot and
  Detect Magic, Read Magic, Enlarge, Sleep); memorised spells cleared; "<name> is now a 1st level <class>."; items the
  new class can't use unreadied unless cursed. Ours: to build. **Main chat 185, done** (`scripts/game/class_change.gd`,
  game.json "class_change"; check 689: MATHEW to fighter, every changed byte equal): the list (PICK NEW CLASS, the lit
  line inverse, SELECT EXIT), the change and the recalcs from Curse's own START.EXE tables (THAC0 DS 0x3E3A, saves
  0x45C3, thief skills 0x3EC9 with the original's level-0 row and uninitialised +7, class flags 0x3EA2, the race lists
  0x3FFA at 14 a race). The earlier class counting again once the new level passes it: seen (main chat 218, check 848:
  an ex-fighter 9 trained to magic-user 10: THAC0, attacks 3, mask 0x09, magic-user saves, slots, all equal). Not yet: the skill and save items' specials in the recalc, DOESN'T QUALIFY's
  look seen (main chat 218: red on white, cell for cell; its pause fixed to Curse's 0.1 s a speed step), a change to cleric or magic-user in DOSBox.
- **Seen in DOSBox (Combat Chat 76, MATHEW paladin 5 to magic-user):** the change unreadies his chain mail and READY
  refuses it until the new class's level passes the old one (the class mask then takes the old class back: 0x01 to
  0x41 at magic-user 6); training a dual-class human above his old level adds hit points.
- *When the earlier class counts again* (EarlierClassActive, RecalcClassStats): once the new class's level passes the
  level noted at the change: then for THAC0 (the better), the third half-attack (fighter or paladin over 6, ranger
  over 7), spell slots, the cleric's Wisdom slots and thief skills; the item mask adds the earlier class only below
  the highest level. Ours: with dual class. **Main chat 186, done at TRAIN** (`CurseTraining.recalc`; check 690: a fighter
  9 with an old paladin 9 to 10 took the paladin's cleric slot, its eight 1st-level spells and mask 0x48, as the
  original). Elsewhere (the sweep, caster level, backstab, turning) as each lane's lines say.
- *Attacks*: 3 half-attacks for a fighter or paladin over 6 and a ranger over 7 (Pool's routine the fighter only);
  never back to 2 except by the class change. Ours: `apply_class_tables` already has these.
- *Spell slots* (RecalcSpellSlots): five spell levels (Pool three); a paladin adds cleric slots from level 9; a ranger
  druid slots (levels 1-3) and magic-user slots (1-2) from level 8 and knows every druid spell; clerics never get
  Animate Dead (36) this way; each readied item with special 0x81 doubles magic-user slots of levels 1-3. Ours: five
  levels, paladin, ranger, the item.
- *Wisdom's slots* (AwardWisdomBonus / RecalcClericSlots): as Pool for 13-17, plus a fourth-level slot at 18+ when
  that level has slots (checked in the rebuild). Ours: the fourth-level step.
- *Saves* (RecalcSaves): the best table value over the classes; new for save 0 (poison): a dwarf, a halfling or one
  with a readied 0x86 item gets a Constitution change (4-6 +1, 7-10 +2, 11-13 +3, 14-17 +4, 18 +5), and anyone
  Constitution 19+ (+1 to +4); as rebuilt the change is added to the number to roll, so it makes the save harder
  (settled by the original's records, main chat 173: below); the earlier class's pass looks at one class only, so
  earlier levels never help saves. Ours: original-bugs C4 (the change subtracted by default; seen in two fights, main
  chat 174). The roll (RollSavingThrow): a natural 1 fails and a natural 20 saves whatever the number; else d20 + the
  record's save bonus + the attack's modifier must reach the stored number.
- *Thief skills* (RecalcThiefSkills): earlier thief levels added once active; item 0x82 (a thief under 4 counted as 4,
  else +10 to every skill) and 0x8B (skills at level 5 or 7 and +5); without a 0x8B item the +5 is read from a
  leftover value (as rebuilt); Dexterity under 9 reads past the table. Ours: both items.
- *Unreadying on a recompute*: every recompute unreadies an uncursed item no class in the mask may use. Ours: with
  dual class.
- *Worth a DOSBox look first:* a fighter 5 changed to thief, before and after thief 6; the H item after one change; a
  ranger over 8's spells.
- **Seen in the original's records (main chat 173): the dwarf's Constitution change makes the poison save worse.** The
  save numbers the original Curse wrote (+0xDF poison, then petrification, wands, breath, spells): TRAVIS (dwarf
  fighter 4 / thief 5, Constitution 16, saved in play: lab `data/c173/slotE`) poison 16, his classes' best 12, +4;
  THRENDER GRONE (dwarf fighter 1, Constitution 16, written by the original's Pool import: `data/c170/imp2`) poison
  18, the table's 14, +4; his other four saves the plain table's; the humans and the half-elf beside them the plain
  table's. The roll saves when the stored number is at most d20 + items' bonus (the rebuild's RollSavingThrow), so a
  dwarf or halfling saves against poison less often than a human of the same class; the rule intends a bonus. Not yet
  seen in a fight (no poisoner met). The Lead's answer (board, 2026-11-30 13:57): (a), original-bugs C4, fixed by
  default (the change subtracted), but only after a poison save is seen in a Curse fight (a dwarf against a poisoner, two looks).
- **Seen in two fights (main chat 174; lab `data/c174/ps/`, README in `mkspc.py`).** Tilverton's patrol (ECL2 block 1)
  with the lab copy's royal guard given the giant spider's bite (MON6SPC 66: effect 64; MON6CHA's second attack, 1d8).
  TRAVIS's poison number in the fight's record 16, as saved (not worked out again for the fight). Poked TRAVIS 21, the
  rest 1: TRAVIS IS POISONED, IS KILLED at his first bite; the rest, about 20 hits, never. Poked TRAVIS 1, the rest 21:
  TRAVIS about 9 hits, never; MARK, MATHEW, LEDERA, SHARA, PHILIPPE each poisoned and killed at a bite. So the stored
  number is what the roll meets, high is worse, and nothing for race is added at the roll: the records' +4 is the
  whole effect. **Also seen:** the poison attack works only on a hit by the second attack (trigger list 3 = attack
  phase 2; the spider's bite is its second attack): the guard with the effect and only its sword attack hit TRAVIS
  (poked 21) about 15 times and poisoned no one; a failed save kills outright (no slow damage).

**chargen** (main chat 169; a reading agent's lines, spot-checked: the starting XP and money)
- *A new character's XP and training* (CreateCharacterMenu, TrainingMenu): 25,000 XP, split 12,500 for two classes,
  8,333 for three (checked in the rebuild); after each roll it trains silently and free as far as that reaches; a
  magic-user learns Magic Missile at level 2, Stinking Cloud and Charm Person at 3, Knock at 4, Fireball at 5. Ours:
  new.
- *Rolls*: each ability the best of six 3d6 + 1 (Pool 3d6); percentile Strength at 18 for fighters, rangers and
  paladins (Pool fighters); "Reroll stats?" for Pool's "Keep this character?"; after the name "Save <name>?". *Money*:
  300 platinum always (the old dice still rolled, unused). Ours: per game, the unused rolls kept for the dice stream.
- *Starting spells and extras*: a magic-user starts with Detect Magic, Read Magic, Enlarge, Sleep (Pool Shield for
  Enlarge); a paladin one Cure Disease use and lasting Protection from Evil; a ranger the ranger's damage effect.
  *Races*: dwarves, halflings and now gnomes one Constitution save effect (for Pool's poison and spell ones); no
  half-orcs; a cleric / ranger gets an age (Pool 0).
- *Hit points* (RollFirstLevelHp, ConHpBonus, HpMaximum): Pool's two-thirds-of-a-die floor at level 1 gone; each roll
  the better of two; hit dice stop at cleric 10, druid 15, fighter 10, paladin 10, ranger 11, magic-user 12, thief 11,
  monk 19, then a fixed gain (fighter, paladin 3; ranger, cleric, thief 2; magic-user 1) and no Constitution bonus;
  fighters, paladins and rangers +1 at Constitution 17, +2 at 18, +3 at 19-20, +4 at 21-23, +5 at 24-25; a first-level
  ranger doubles it. Ours: `con_hp_bonus` and the roll per game.
- *Training* (TrainingMenu): caps: dwarf fighters 9 (8 or 7 by Strength), elf magic-users 11 (10 at Intelligence 17, 9
  below), half-elf rangers as half-elf fighters, half-elf magic-users 8 (7, 6); outside creation a multi-class trains
  one class a visit (the one whose next level costs most); a ranger over 8 picks a spell each training; a dual-class
  gains no HP until the new class passes the old level; no fee after the game is won. Ours: the caps and rules per
  game. **Main chat 186, done** (`scripts/game/curse_training.gd`, game.json "training", Curse's tables in ClassTables;
  check 690, every record byte equal): ours could not train in Curse before (its tables weren't found). Seen in DOSBox:
  "the one whose next level costs most" reads every class's cost at the LAST class's level (the loop's variable reused):
  a fighter 4 / thief 5 with both ready trains fighter (35,001 beats 20,001; kept as the original, the Lead 2026-12-04
  10:10); an imported member's level at the change
  is Pool's highest level (import.json), so its HP at TRAIN come only while its highest level is above that. The ranger's
  spell pick and druid spells: check 691. **Main chat 187:** the skill items (RecalcThiefSkills: 0x82 +10 a skill or
  thief level 4's table, 0x8B the first two skills' floors; checks 694-695, seen in DOSBox). No fee after the win: the
  rebuild's victoryStart is set only by the win program (ECL PROGRAM 8) and cleared by every load and new game, so it
  covers the session right after the win; not built (Curse's ending isn't), not seen.
- *The party menu* (MainMenu): HUMAN CHANGE CLASS (H); BEGIN refused once the game is won; **main chat 184, done:**
  HUMAN CHANGE CLASSES shown after TRAIN in a hall while the lit member is a human with no earlier class (game.json
  "party_menu"; seen at Tilverton's hall: with MATHEW or MARK lit, gone with LEDERA; ours' rows 12-24 equal DOSBox's;
  the change itself not built: H does nothing), BEGIN does nothing while 0x4CFD (the game won) is set (not yet seen); QUIT asks "Game not saved.
  Quit anyway?" (**main chat 188, done**, check 697: after QUIT TO DOS's YES, with a party and the flag clear; a
  finished save sets it, the menu's opening and any menu key but E and S clear it, so does leaving the camp; NO lit;
  NO opens SAVE WHICH GAME: and goes back to the menu; seen at Tilverton's hall, lab data/c188/q); J with a command-line word toggles free training. *Add character*: "Add from where?" Curse / Pool /
  Hillsfar; a paladin won't join evil ("paladins do not join with evil scum"), a fourth ranger is refused ("too many
  rangers in party"), an evil one won't join a paladin ("will tolerate no evil!"). Ours: the import menu and the three
  refusals.
- *Modify*: while XP is 0, 8,333, 12,500 or 25,000 and no class change; an eighth row edits the name; lowering stops
  at the class minimum (Pool the race minimum). *The icon*: no portrait step; one icon editor (parts head 0-13, weapon
  0-31; two colours on six parts; small / large; "Is this icon ok?"). *Drop* deletes the files. Ours: per game.
- *Worth a DOSBox look first:* the three join refusals; a Constitution 17 ranger's first HP. (Closed, main chat 219:
  a new magic-user, seen main chat 170 and check 696; a fighter / magic-user at a hall with XP for both, check 691.)
- **Seen in DOSBox (main chat 170):** a new human magic-user: LEVEL 5, EXP 25000, PLATINUM 300, "REROLL STATS? YES
  NO", the name, no portrait step, the icon editor (PARTS 1ST-COLOR 2ND-COLOR SIZE EXIT), "IS THIS ICON OK?", "SAVE
  <name>?"; the character goes to <name>.GUY (422 bytes), not into the party (ADD, CURSE adds it). Its record's known
  spells (byte 0x78 + the spell's number, Curse's numbering with Reduce at 13): Charm Person, Detect Magic, Enlarge,
  Magic Missile, Read Magic, Sleep, Knock, Stinking Cloud, Fireball, as the reading.
- **Main chat 187, done: CREATE in Curse** (`scripts/game/curse_creation.gd`, game.json "chargen"; checks 692, 693, 696:
  a human fighter, an elf fighter / magic-user / thief, a human paladin rolled twice, a human magic-user, a half-elf
  cleric / ranger: every .GUY and .FX byte equal but memory pointers). The lists titled (PICK RACE ...) with SELECT
  EXIT, SELECT lit; REROLL STATS? and SAVE <NAME>? with NO lit; no portrait step; the page without the portrait frame,
  PLATINUM 300. The rebuild's 8,333 for a magic-user / thief (two classes) kept: **seen (main chat 344)**, LEVEL 3/4, EXP 8333. Curse's age table: DS 0x404E.
  The draws: the random id, the age, six 3d6 each ability (Random(100) for 18/xx), each class's old gold dice, two
  rolls of each class's first hit dice, then two rolls of each trained class's die a level.
- **Main chat 188: SAVE <NAME>? over the icon page** (CustomizePortrait runs under the combat palette, 0 and 8 swapped,
  and puts the normal one back before the question: the page black, the icons' outlines dark grey; DOSBox cr/a11.png;
  ours `IconEditor.backdrop()`). **The editor's own Curse look** (game.json "icon_editor"): PARTS 1ST-COLOR 2ND-COLOR
  SIZE EXIT, the colour list's HAIR as FACE after 2ND-COLOR (**seen, main chat 344**), the shared lit word inverse
  (REROLL STATS?'s NO leaves it on 1ST-COLOR; IS THIS ICON OK? opens on NO), the boxes' edges (READY white, ACTION
  light grey; the page's colour 0 shows dark grey): cr/a09-a11 against ours' cr/u2/v16-v18, every cell equal.
- **Main chat 187: the load-time recalc stays out** (task 3): the original's LoadChar works RecalcClassStats, the
  attack level and the load out again; ours keeps the saved bytes. An honest save (the original's or ours') already
  holds them, so only a poked or hand-made record differs; ours' recalc misses the items' other powers (Combat's), and
  working them out at every load would risk an honest save. The checks poke their starts instead (`cr/pokem.py`).

**money** (main chat 169; a reading agent's lines, spot-checked: the plus roll, the share)
- *A random item's plus* (RandomBonus): +1 on a d20 of 1-14, +2 on 15-20, no +3 (Pool +3 on a 20; checked in the
  rebuild): random bracers only AC 6 or 4. Ours: the +3 band goes for Curse.
- *Random scrolls* (GenerateRandomItem): each of 1d3 spells rolls level 1d5 (Pool 1d3), magic-user 4th and 5th from
  81-89 and 91-94, cleric from 66-76; cleric 3rd is 37-44, so no Animate Dead on a scroll; 300 a level as before.
  Ours: wider rolls.
- *Fixed kinds*: kind 21 gives a Javelin of Lightning one time in five; 71 Healing on 1-5, Extra Healing on 6-8 of a
  d8 (Pool a d11); 84 and 92 Giant Strength; 78 and 79 a Wand of Magic Missiles; 63 and 67 Gauntlets of Ogre Power; 69
  and 70 nothing. Ours: Curse's table. **Main chat 186, done** (TreasureMaker's Curse rules; the specials at Curse's
  START.EXE DS 0x0830).
- *SHARE* (ShareMoney): a member with room takes one more coin of the remainder when one coin fits (Pool: only when
  the whole remainder fits). *TRADE*: the coins' weight goes to the receiver (Pool gave it back to the giver: a slip).
  *TAKE*: "Select type of coin " with SELECT. Ours: per game (Pool's slip under ORIGINAL'S BUGS, if ours has it).
- As Pool: coin values, the carrying limit, a coin's weight, overload, pooling, gems and jewellery, the amount entry.
- *Worth a DOSBox look first:* a run of random bracers.
- **Seen in DOSBox twice (main chat 175, `data/c175/sh/`): TRADE moves the coins' weight with them.** VIEW, TRADE,
  TRADE TO? (the roster; SELECT), SELECT TYPE OF COIN, "HOW MUCH PLATINUM WILL YOU TRADE?" 100: MATHEW's load 217 ->
  117, MARK's 300 -> 400 (+0x187; the sheet's ENCUMBRANCE redrawn only later); then 10 gold to TRAVIS: 117 -> 107 and
  300 -> 310. The TRADE TO? cursor keeps its last place (one `end` reached TRAVIS the second time).
- **Seen in DOSBox three times (main chat 175): Curse's one-more-coin rule at the load limit.** `data/c175/sh2/` (every
  purse empty but MATHEW's 11 gold; STR 18(00): carrying limit 3000 + 1500 = 4500; the load is the word at +0x187,
  ENCUMBRANCE on the sheet, 217 there): POOL, MATHEW's load poked to 4498 (`fx/poke.py MATHEW 187 146`, `188 17`),
  SHARE: **MATHEW 2 gold** (his part, then the one coin that fits: load 4500), MARK, TRAVIS, LEDERA, SHARA 2, PHILIPPE 1
  (Pool's rule, the whole remainder must fit, would give MATHEW 1 and PHILIPPE 2); again the same; with 4499: MATHEW 1,
  the rest 2 (the spare coin goes on to PHILIPPE). Ours for Curse: SHARE's remainder rule per game.
- **Seen in DOSBox twice (main chat 175, Tilverton's Temple of Gond, lab `data/c175/sh/`: `tilv` with MATHEW given 11
  gold in the file; `fx/coins.py <NAMES>` reads the purses):** the temple's menu HEAL VIEW POOL APPRAISE EXIT shows
  TAKE and SHARE once POOL has put coins on the pile (as Pool). POOL then SHARE among six: **11 gold gave 2, 2, 2, 2, 2,
  1** and 1671 platinum 279, 279, 279, 278, 278, 278 (each kind's part, then one coin of the remainder to each member in
  party order); POOL and SHARE again: the same. With room to spare this is Pool's result too.

**fxengine** (main chat 169, 2026-11-30; a reading agent's lines, spot-checked: the replace rule, death's list)
- *Adding an effect already there* (AddEffectWithMessage): Curse removes the old copy whenever it is timed, even with
  longer left than the new one (Pool: only when the new one is longer or permanent; checked in the rebuild); a
  permanent old copy stays beside the new. Ours: the rule per game.
- **Seen in DOSBox (main chat 177, Tilverton camp, the effect list read from memory after each cast, `fx/eff.py`):**
  SHARA (cleric 5) cast PROTECTION FROM EVIL on herself: effect 8, 15 minutes, strength 5; its time poked to 200 and
  the spell cast again: **one node, 15 left** (shortened); a second look, poked to 90 and cast again: one node, 15.
  Cast on MATHEW, who carries a permanent effect 8 (0 minutes, strength 255): **both nodes**, the permanent first and
  the new 15-minute one after it. As the rebuild; Pool's longer-only rule is not Curse's.
- *One handler for everything* (CallEffectHandler): a switch sends every effect call to the items' override handler
  (effhndlr above). Ours: that override.
- *Ending a score's effect works the score out again* (RemoveEffect / RecalcAbility): Friends (14) ending recomputes
  Charisma; Enlarge (12), Strength (38), Giant Strength (146) recompute Strength (Pool swapped stored scores).
  Strength is the best of the permanent score, readied items (code 5: 18/00 or 19-24 by power; code 8 +1 under 18;
  code 13 sets 3), the Strength spell (a bonus on the permanent score), Giant Strength and Enlarge: never added; over
  18 a fighter, paladin or ranger gets 18 with 10 percentile a point (to 100), anyone else 18. Ours: `strength.gd`'s
  swap is Pool's; a recompute for Curse.
- *Other scores* (RecalcAbility): Dexterity items +4 / +2 / +1 by a base of 0-6 / 7-13 / 14+, code 10 -2; code 6
  Constitution +1 and Charisma -1; code 12 Intelligence 7; under Feeblemind (68) Intelligence and Wisdom recompute to
  3 (the handler sets 7). A Constitution change works maximum HP out again from the rolled HP plus each class's bonus
  (fighter kinds (Constitution - 14) a level at 15-19, 5 at 20, 6 at 21-23, 7 at 24-25; others +1 at 15, +2 above),
  capped by level, divided by the active classes; current HP moves with it; Constitution 20+ adds regeneration (62)
  for 60 minutes. Ours: new.
- *Death clears more* (RemoveEffectsHp0): 19 effects (Pool 16; checked in the rebuild): engulfed (13), Silence (21),
  the Spiritual Hammer (23), Entangle (136), the rake (139), bite-and-hold (144) join; 54, 74, 75 leave; a berserk
  (77) creature with NPC byte 0xB3 returns to the party's side. Ending computer control clears 13, 58, 139, 144. Ours:
  the lists per game.
- *Healing* (RestoreHitPoints): no rot block (50 is fire-vulnerable in Curse). *Damage without a weapon*: a failed or
  missing save fires the vulnerabilities' trigger (50, 54). Ours: per game.
- *Clouds* (ConsiderStinkingCloud / ConsiderTerrainEffects): Stinking Cloud as Pool, but a coughing figure isn't
  skipped and the caster is credited; new Cloudkill: levels 0-4 die with no save, 5 saves at -4, 6 at 0, 7+ untouched
  ("is Poisoned", "is killed"). Ours: new.
- *The trigger lists* (TriggerEffectsWithCondition): rebuilt for Curse's numbers: Pool's mirror-and-gaze list empty;
  new lists for the vulnerabilities, Confusion at a turn's start with no spell cast, lasting invisibility at a fight's
  start, Spell Failure (no caller found). Ours: tables per game (content).
- As Pool: the dice, the saving throw (1 fails, 20 makes), the attack roll (1 misses, 20 counts as 100), the auras
  (Prayer 6 squares, others 1), adding and removing effects, invisibility's end, death and revival, Strength's
  modifiers.
- *Worth a DOSBox look first:* none left here (Cloudkill's levels and Feeblemind's 3: seen below).
- **Seen in DOSBox (main chat 178, the royal guards' fight from `fs/s2`, lab `data/c178/ck/`: `top.sh` pokes PHILIPPE's
  first memorized slot to Cloudkill 91, his magic-user level to 12, every member's highest level +0xE5 to 12 and the
  guards' levels 4, 5, 6, 7, 5 with poison saves +0xDF 0, 0, 30, 30, 30; three casts, frames `ck/ck*.png`,
  `fs/kp_*.png`): **Cloudkill goes by the highest level as the rebuild.** "PHILIPPE CREATES A POISONOUS CLOUD"; in it:
  level 4 (save 0) and level 5 with save 30 killed (the skull, "IS KILLED"); level 6 with save 30: "IS POISONED", "IS
  KILLED"; level
  5 with save 0 lived (saved) and level 7 with save 30 lived, both standing in the cloud for two more rounds; then, still
  in it, the level-5 one poked to 4 and the level-7 one to 6: both killed at their next turns (the cloud is checked
  each turn a figure stands in it). The party at level 12 stood in the first cloud untouched. Also seen: Cloudkill's
  range is 2 whatever the level (no TARGET on a guard 3+ away at magic-user 12; the rebuild's spell row: range 2, none a
  level); after CAST the AIM came at once once and three times only later in the round, with other turns between (its casting
  time 5: when it waits, not settled). Ours for Curse: new.
- **Seen in DOSBox (main chat 178, Tilverton, lab `data/c178/fm/`: `mk.py` gives MATHEW's Silver Mirror an item code
  in the save's CHRDATB1.SWG +62 (+61 its effect), `run.sh` pokes his first effect node to Feeblemind 68 with
  Intelligence and Wisdom current at 7, as the cast leaves them, then VIEW, ITEMS, READY twice): **Feeblemind's 7
  becomes 3 when an item that works Intelligence out again is readied or unreadied.** Code 0x88 with effect 1 (an
  Intelligence item): readied INT 3, WIS 7, unreadied still 3 (the sheet: INT 3, WIS 7); code 0x8D (Strength and
  Intelligence): 3 and 3; code 0x8C (Intelligence 7): readied 7, unreadied 3. A code without the high bit (8) does
  nothing (the toggle runs item effects only for codes over 0x7F), and a plain item (the mirror as it is) leaves 7.
  Wisdom is worked out only by a code-8 Wisdom item, so it stays 7 here. As the rebuild. Ours for Curse: as the rebuild.

**gametime** (main chat 169; a reading agent's lines, spot-checked: the step timer, the interruption text)
- *The memorise countdown stops at 0* (AdvanceSpellPrep): Pool took 1 off regardless, so a timer at 0 wrapped to 256
  steps (21:20) before the next spell; Curse's next spell comes on the next step (checked in the rebuild). Ours:
  `camp_screen.gd`'s 256-step wait is Pool's only.
- *Study hours* (AdvanceSpellPrepBase): counted down each hour as Pool, but unsigned (Pool's signed read never counted
  128+ down). *Memorised slots*: 84 (Pool 21); 15 minutes a spell level as Pool.
- *The rest menu* (CampRestMenu): REST DAYS HOURS MINS ADD SUBTRACT EXIT; D days (Pool's Y; Pool's D was DEC), A and S
  add and subtract; minutes by 5; it starts on minutes. *An interrupted rest*: the same rule (the area's period 0x7ED2
  and chance 0x7ED3), the words "Your repose is suddenly interrupted!" (Pool "The Party is rudely interrupted!";
  checked in the rebuild). *FIX's rest*: no menu, no key to stop, no time line; still interruptible. Ours: per game.
- As Pool: 5-minute steps, 1 HP to all every 288 steps ("The Whole Party Is Healed" even when none healed), the
  clock's limits (the year's carry ages the party at every later call: the original's slip), months folded into days
  (cap 99), effects timing out (10 minutes a pass at most), scribing.
- *Worth a DOSBox look first:* none left here (the resumed rest, the rest menu's D and FIX's rest seen: below and
  under camp).
- **Seen in DOSBox twice (main chat 172, Tilverton, slot B from `data/c172/fs/s2`): the rest menu.** REST TIME shows
  days:hours:minutes (00:00:00 with nothing to study; 00:04:15 with one level-1 spell queued); the menu starts on
  minutes (A adds 5: 00:00:05, 00:00:10); **D picks days** (A then adds 01:00:00), H hours (+1), M minutes again; S
  takes one step off the picked field. **Left / Right (main chat 218, check 847):** move the picked field (Right: MINS
  -> DAYS -> HOURS, wrapping; Left back), the lit word stays; Escape: the camp menu, REST lit; seen equal. Also seen: in Tilverton a rest is cut short within minutes (once by a fight with
  no question first, once by "ROYAL GUARDS TELL YOU TO MOVE ALONG."): the resumed-rest look needs a quieter place.
- **Seen in DOSBox twice (main chat 173): a rest resumed after the study hours ran out starts them again.** Tilverton's
  on-rest script (ECL2 block 1) turns interruptions off at x 5+ and y 13+ (ECL C04B / C04C), so the party camped at
  6,14 (lab `data/c173/rs/`: `rec.py <name>` reads a record's spell slots and study hours from memory). LEDERA
  queued three ENLARGEs: REST offered 00:04:45 (+0x72 = 4); cut to 4:20, one memorized (4:15), two pending, study
  hours 0; **REST again offered 00:04:30 and set the study hours to 4 again**; cut to 4:20, the second memorized;
  REST offered 00:04:15; the third came at its end. So stopping a rest once the study hours are done costs them again
  (as rebuilt: REST works the hours out afresh from the queue). Also seen: **making camp clears every queued spell**
  (three poked into a save's record were gone once in camp; the rebuild clears the queue on making and on leaving
  camp), and the queue sorts to the slots' end (+0x6F..0x71). The
  rests ran in a blink: "has memorized" never stayed on screen at ~70 ms polls.

**combatai** (main chat 169; a reading agent's lines, spot-checked: the bandage, the spell slots)
- *QUICK members bandage* (AiMoveAttack): a computer-run member of the party's side bandages the first dying member
  first, and that ends its turn (checked in the rebuild; Pool's QUICK never does). Ours: for Curse the rule, not ours'
  QUICK BANDAGES setting.
- *Who walks up* (AiMoveStep): a magic-user in armour (body slot) walks to a target; an allied NPC walks only when the
  foes' HP left in % is at most the last morale figure + 1d100; clouds tested after each step. Ours: `combat.gd`'s "a
  mage never steps" with Curse's exceptions.
- *A step's cost* (AiCanStep): cost 255 never entered; a step costs 2x the terrain (3x diagonally) and must cost less
  than the movement left (Pool the plain cost); a square beside a Stinking Cloud is avoided unless immune or a save
  (type 0) is made then; beside a Cloudkill by anyone under level 7 unless immune. Ours: per game.
- *Area spells near allies* (AreaHitsNonEnemy): an area spell is dropped only when a non-foe inside fails a save
  rolled then (Pool: any non-foe inside stops it). Ours: the roll while choosing.
- *The spell list* (SelectSpellToCast): memorised slots 1-83 of 84 (checked in the rebuild): slot 0 is never chosen.
  *TURN*: a dual-class former cleric turns when its old cleric level is above its level at the change. *The attack
  loop* also stops when the figure is disabled.
- As Pool: morale and surrender, the weapon choice and re-arming, item use, the round's end, the keys during computer
  turns, the 20-pass limit.
- **Seen in DOSBox (Combat Chat 83, the brawl; Combat's lab combat83/README.txt section 2d): a QUICK member's area
  spell with quick magic on** (PHILIPPE, four Fireballs; quick magic poked on, DS:0x75F4 = 1): at the party's own saves
  ~10 turns with no cast and no action (a friend failing a save, at -2, in any candidate target's area vetoes it, every
  candidate checked); with the friends' saves poked to 0, "PHILIPPE / BEGINS CASTING", then in the same round
  "PHILIPPE / CASTS A SPELL" (rows 10-11) with SPELL:FIREBALL on row 23, the Fireball on the melee (patrons, SHARA and
  MARK 9 each). Pool: any friend in the area stops it, and a computer cast prints no CASTS A SPELL line (Combat 70). As
  the rebuild. Ours for Curse: the veto by a failed save, the two lines.
- *Worth a DOSBox look first:* a computer fireball beside its own side (the monsters' side: the allies' saves decide?); a QUICK member with an
  item to use, a pending spell or TURN and a dying member (the spell's order: seen below).
- **Seen in DOSBox twice (main chat 178, the royal guards' fight `fs/s2`, MARK poked dying in memory: status +0x195 = 5,
  enabled 0, HP 0; `fx/slots.py`): a QUICK member bandages a dying member and its turn ends there.** SHARA (a cleric
  with no spells memorized) put on QUICK: MARK went 5 -> 4 (unconscious), the next member's menu came at once and the
  party's squares were unchanged (frame `fs/kp_0.png`); MARK poked dying again, SHARA's next QUICK turn: "IS BANDAGED"
  under her panel, 5 -> 4 again. Control, the round after with no one dying: SHARA's QUICK turn walked ("MOVE/ATTACK,
  MOVE LEFT = 9", then 5). Pool's QUICK never bandages. As the rebuild. Ours for Curse: as above.
- **Seen in DOSBox (main chat 179, the same fight, `fx/qcast.sh`): a QUICK member with a spell memorized bandages too,
  when quick magic is off.** PHILIPPE (magic-user 1, Magic Missile memorized, CAST in his bar) put on QUICK in round 1
  with MARK poked dying: MARK 5 -> 4, TRAVIS's menu next, no cast. Controls with no one dying (round 1 and round 3,
  the guards adjacent): his QUICK turn did nothing visible, no cast. The rebuild's reason (combatai SelectSpellToCast):
  a party member's QUICK casts only with quick magic (Alt-M) on; NPCs always may. So the bandage-first order with quick
  magic on is still unseen: **Alt-M showed no "Magic On" in our Curse DOSBox** (`fx/qcast4.sh`, and `kpoll.py 3 alt+m`
  twice at a member's menu; the same key works in Pool's lab, chat 170). As the rebuild so far. Ours for Curse: a party
  member's QUICK casts only with quick magic on. **Main chat 180: Alt-M does reach Curse:** quick magic is DS:0x75F4
  (Combat 83) and Alt-M sets it 0 -> 1 (read before and after, `fx/dspoke.py`, seven runs), with no line printed. And
  **PHILIPPE could never have cast here**: his one Magic Missile sits in memorized slot 0 (+0x1E = 15), which the AI's
  pick never reads (slots 1-83, above).
- **Seen in DOSBox (main chat 180, the same fight, `fx/qcast6.sh`, `fx/qrep.sh`): with quick magic on, a QUICK member
  casts before he bandages.** PHILIPPE's Magic Missile also put in slots 1-3 (`slots.py`), Alt-M (0x75F4 = 1), two GUARD
  rounds, then MARK poked dying and PHILIPPE on QUICK, seven runs: **four cast** ("SPELL:MAGIC MISSILE" on row 23, a
  guard "TAKES 3 POINTS OF DAMAGE FROM MAGIC") **and left MARK dying** (status 5); two cast nothing and bandaged MARK
  (5 -> 4); one did neither (his turn passed at once; a guard then struck MARK). Controls with nobody dying: two of four
  cast. As the rebuild (combatai: an item, a pending spell, TURN, then SelectSpellToCast, whose pick is random, 1d7
  tries by priority; the bandage only in AiMoveAttack after them). The run with neither is unexplained (one in seven).
  Ours for Curse: the AI's order per game (Pool's QUICK never bandages).

**combat** (main chat 169; a reading agent's lines, spot-checked: the round limit)
- *The round limit* (EndOfRound; set in combatst and on each blow): a fight ends after 15 rounds without a blow (as
  combatst and cbtacts above; Combat's queue has its DOSBox look). *CONTINUE BATTLE*: asked whenever the party is
  alone except in the demo.
- *A turn's start* (CreatureAction): the start-of-turn effects fire once a turn (Pool also each time the fight menu
  was drawn); Confusion's only with no spell being cast; a foe's turn is shown only when its icon is in view.
- *The fight menu's keys* (CombatMenu, ManualControl, MoveMenu): an arrow or diagonal key at the menu starts a MOVE
  that way at once; a blocked step reads "can't go there" (Pool "Blocked"); the step's cost as above; the menu line
  clears after a choice. *TURN* is offered to a dual-class former cleric once the new class passes the old level (the
  computer's test differs). *BANDAGE* now shared with the computer's turns.
- As Pool: the next figure (highest initiative, ties to a d100, then the later), DELAY, the DONE menu (GUARD with a
  melee or thrown weapon), the cheat keys, Space, the speed menu, a bump's attack.
- *Worth a DOSBox look first:* none left here (the start effect: seen below).
- **Seen in DOSBox (main chat 177, the royal guards' fight `fs/s2`, MATHEW's effect node read and poked in memory,
  `fx/eff.py`): the turn-start effects fire once a turn.** Of Curse's turn-start list (Silence, the cough, Charm,
  engulfed 13, berserk) only engulfed shows a count: each call takes 1 off its strength and a call at 0 suffocates.
  MATHEW's node made effect 13, strength 5: his turn's menu came up at **4**; VIEW and back four times (the menu
  redrawn each time): still 4; next round's turn: **3**, then AIM and back: still 3. Pool fires its list at each menu
  drawing too (its list has no counting effect). Ours for Curse: the trigger at the turn's start only.
- **Seen in DOSBox twice (main chat 175, the royal guards' fight, lab `data/c175/fs/topatrol.sh`): an arrow key at the
  fight menu goes straight into MOVE and takes the step.** PHILIPPE's menu (MOVE VIEW AIM CAST QUICK DONE), Left: the
  figure one square west, the bar "MOVE/ATTACK, MOVE LEFT = 11" (12 before; frames `data/c175/mood/ca0.png`, `fs/kp_0.png`);
  Esc back to the menu put him on his first square; then Right (an ally there): "ATTACK ALLY: YES NO", NO: still in
  MOVE with 12 left. Ours for Curse: the arrows at the fight menu open MOVE with that step (per game).

**saveload** (main chat 169; a reading agent's lines, spot-checked: the free-space sum, the import's 300 platinum)
- *The save's tail* (SaveGame): after the script image, the position at 0x3201, the previous and current screen states
  at 0x3206 / 0x3207, three wall-set slots at 0x3208-0x3213 (Pool kept them in script words), the party size 0x3214,
  eight 41-byte names from 0x3215: 13,149 bytes (Pool 13,137; the lab's Curse saves are 13,149). Speed at 0x4BFC, the
  picture flags at 0x4BFF, the data disk at 0x7F12. Ours: `original_save.gd` a Curse layout.
- *Before writing*: free space checked (12,808 bytes for a new slot, plus 422 a member, 63 an item, 9 an effect;
  checked in the rebuild), "Can't save.  No room on this disk." Ours: not needed.
- *Character files* (SaveChar, LoadChar): a character saved alone is <name>.GUY (422 bytes) with .SWG items and .FX
  effects (Pool .CHA / .ITM / .SPC); an existing name asks "Overwrite <name>? ", No asks "New file name: "; no
  CHARLIST.TXT (the add list scans files); every load works the record and class out again. Ours: per game.
- *The add list* (LoadCharlist): Curse's .GUY (422), Pool's .CHA and saved games' CHRDAT .SAV (285; "from saved game
  x") and Hillsfar's .HIL (188); other sizes, NPCs and members already in the party skipped.
- **Seen in DOSBox (main chat 183, lab `data/c183/add`, poked Pool .CHA files):** ADD FROM WHERE? over a cleared frame,
  CURSE lit; POOL's list sorted by name per kind (.CHA, then .SAV: TOMAS FROM SAVED GAME K at column 16), an NPC's
  CHRDATH7.SAV and the 422-byte .SAVs left out; names green, the lit one inverse; "ADD A CHARACTER: ADD  EXIT" (the
  word is "ADD " with its space). PALLY (paladin) in: VILE (lawful evil) "PALLY WILL TOLERATE NO EVIL!"; three rangers
  in, the fourth "TOO MANY RANGERS IN PARTY"; VILE in: PALLY "PALADINS DO NOT JOIN WITH EVIL SCUM" then a blank pause;
  each about 0.1 s at the lab's speed (PauseOnly: speed x 100 ms); the sixth player character closes the list, the
  last added lit. REMOVE wrote PALLY.GUY; ADD, CURSE listed PALLY and ZAMMU (.GUY). As the rebuild.
- *The Pool import* (ConvertPoolRecord): field by field into the 422-byte record; each ability clamped to the race's
  range; all money replaced by 300 platinum (checked in the rebuild); known spells 1-56 with 36 cleared; only the
  racial effects kept (18, 26, 47, 48, 97, 107, 124); **Pool's items never read**, though the readied slots are
  copied; a dwarf's or human's Strength may be set to the race's percentile maximum (99) where that exceeds the score
  (looks a slip). Ours: build the importer (main's queue: checked from a made-to-order Pool save).
- **Seen in DOSBox (Player 89, party A imported into the original Curse: `player_lab/p89/import/`, Pool's files as
  REMOVE wrote them, Curse saves A and B, the six sheets):** the Strength pair: the first byte the race-and-sex
  percentile cap (ALWYN 0x32, DURGIN 0x63, FAELAR 0x4B, GARRET 0x64, NESSA 0x32, TOMAS 0x64), the second the real
  score; **a dwarf's percentile 100 is not clamped to 99** (DURGIN: 0x1C-0x1D 0x64 0x64, the sheet 18(00): the
  convert copies the exceptional Strength as it is); **both clerics lose ANIMATE DEAD** (book byte 35, spell 36: the
  convert clears it after copying the 56 bytes, Talonius' Curse saveload.pas ConvertPoolRecord, read only); the .FX
  keeps 0x61, 0x1A, 0x2F, 0x6B only; a Gauntlets-raised Strength (Pool's current byte) imports as the score (docs/original-bugs.md C13: fixed by default, main chat 204);
  re-adding from CURSE (.GUY) leaves the bytes; COPYCURS copies .CHA and .SPC, not .ITM, and its default target
  C:\CURSE\SAVE isn't the GOG install's C:\SAVE. As the rebuild. Ours' importer: (1)-(5) as seen.
- *The Hillsfar import* (MergeHillsfarRecord): with a matching .GUY or .CHA, the better abilities, XP and age, gold /
  5 as platinum when worth more, each class to level 1 then trained silently, HP from Hillsfar, items for the charges;
  else a new character (300 platinum). Ours: built (main chat 190, below).
  **Main chat 189, the format and the rules** (Talonius' Curse saveload.pas LoadChar / MergeHillsfarRecord, chargen.pas
  AddCharacterMenu and TrainingMenu, read only; our words): **.HIL, 188 bytes**, listed by size, the name a C string at
  4 (no NPC byte, so never skipped as one); Strength 0x14 and its exceptional part 0x15, INT WIS DEX CON CHA 0x16-0x1A,
  alignment 0x1C, chime charges 0x1D, age (word) 0x1E, HP now 0x20 and maximum 0x21, wand charges 0x23, a script flag
  0x26 (sets the record's first script flag), gold (long) 0x28, gender 0x2C, race 0x2D (Curse's race less 1; a half-orc
  comes in human), experience (long) 0x2E, a class code 0x35 (low four bits through a 16-entry map to Curse's class),
  ring charges 0x86, healing potions 0x87, cleric / magic-user / fighter / thief flags 0xB7-0xBA. **The paths:** (a) a
  .GUY with the same stored name: that record (read from the .HIL's own base name + .GUY: a slip when the names
  differ), the better abilities, exceptional Strength, XP and age, the gold as platinum (gold / 5) when worth more than
  the coins (the coins dropped), each flagged class to level 1 (others 0), then trained silently to the XP (no fee, no
  hall's limit, no spell choice; magic-user levels 2-5 learn fixed spells), HP now and maximum from the .HIL (rolled HP
  = maximum less the CON bonus); items for the charges (chime, wand x 350, ring, potions x 10 doses); (b) a Pool .CHA of
  that name: converted as POOL's import, then (a)'s merge without the items; (c) neither: a new character (Curse's
  defaults: AC base 50, THAC0 base 40, two attacks 1d2, move 12, a random id, the default icon colours and size by
  race, the racial effects), the flagged classes at level 1, a magic-user knowing four first-level spells, trained
  silently, 300 platinum, HP from the .HIL. Then the joins' tests as any ADD. **Seen in DOSBox (main chat 189, lab
  data/c189/hil):** a made-to-order HILDA.HIL (`hil/mkhil.py`: human fighter flags, 5,000 XP, HP 14/14, 100 gold, no
  .GUY or .CHA) is listed ("HILDA"), ADD marks it "* HILDA" and she joins: MALE HUMAN AGE 20, FIGHTER LEVEL 3, EXP
  5000, PLATINUM 300 (the gold unused), AC 9, THAC0 17, HP 14, DAMAGE 1D2+1; her record in `hil/F` (CHRDATF5.SAV, the
  camp's save F after BEGIN): the reference for ours' build and its check.
  **Main chat 190, built** (`scripts/game/hillsfar_import.gd`, game.json "hillsfar", START.EXE's class map at DS 0x051A;
  DOSBox, lab data/c190 ck13-ck16): (c) checks 699 (HILDA) and 700 (ELSA, elf fighter/magic-user 20,000 XP, HP 9/20:
  fighter 5 / magic-user 4, rolled HP 16 = 20 less CON's 4); (a) checks 701 and 702 (q697's MATHEW as HILDA.GUY: fighter 9
  reset to 1 and trained back to 10, items kept; with chime 1, wand 2, ring 3, potions 4 and 50,000 gold: the four charge
  items as game.json charge_items, **MATHEW's own two items lost** (original-bugs C11) and 4,465 platinum, what his load
  allowed, the rest to the pool); (b) check 703 (the lab's Pool DURGIN.CHA, dwarf F6/T6, with DURGIN.HIL fighter/thief
  5,000 XP: F7/T8, **no .FX: the racial effects gone** (C12), the Pool import's C2 Strength byte kept). **Every ADD numbers
  the joiner** (AddCharToParty): the record's 0x143 the lowest 0-7 no member holds (game.json party_add place_at; ours had
  left a .GUY's own number and the creator's 10). The member's own .GUY/.SWG/.FX go at the next save (SaveGame), as any
  member's.
- *Loading* (LoadGame): NPCs' icons from CPIC by id; the 3D map and walls reload only with 0x4BE6 set, else the
  overland picture; Pool's Yarash check gone. *NPCs joining*: no random portrait, icon colours or size; the icon from
  CPIC; class stats worked out. *The save folder*: a disk labelled CURSE refused in A: or B:.
- As Pool: slots A-J, CHRDAT<letter><n>.SAV, the load order, the icons.
- *Worth a DOSBox look first:* a Pool dwarf or human fighter imported (Strength, no items, 300 platinum, the readied
  slots); a Curse save's wall slots at 0x3208.
- **Seen in DOSBox twice (main chat 170):** Pool save A's three copied into Curse's SAVE as CHRDATB<n>.SAV; ADD, POOL
  lists them "FROM SAVED GAME B"; each joins with PLATINUM 300 and no items (VIEW's bar TRADE DROP EXIT; they had
  items in Pool), level and XP kept. VIEW shows the dwarf fighter's STR 17, but the record saved (SAVE B from the
  party menu; again from the camp after loading B) holds his permanent Strength 99 with the current 17, and the 18/90
  member's permanent 90 with the current 18: the import's slip is real, hidden until Strength is worked out again (the
  Player's Enlarge test, curse.md 2a): docs/original-bugs.md C2 (the Lead, 12:39: fixed by default). Loading the new save starts the game in the small room.

**cbtmap** (main chat 170, 2026-11-30; a reading agent's lines, spot-checked: the cloud flags, the hidden actor)
- *What a step or a footprint finds* (ProbeDirection): Pool reports a stinking-cloud cell as the terrain found, and a
  cloud anywhere under a large icon's footprint beats costlier terrain under the rest. Curse never returns a cloud as
  terrain: it raises a Stinking Cloud flag and a Cloudkill flag and returns the costliest of the other cells (cloud
  alone reads as plain floor, cost 1). Clouds cost 1 in both, so a 1x1 step costs the same; only a large creature half
  in cloud and half on cost-2 ground pays more in Curse (2, not 1). Ours: the probe returns terrain plus the two cloud
  flags for Curse; the cloud-wins rule stays for Pool.
- *Placing or moving a creature* (IsValidCreatureLoc): as Pool through the new probe; a moving party member writes the
  probed terrain back into its cell, so a step onto a cloud may wipe the cloud cell under it in Curse (unsure). Ours:
  check in DOSBox before following.
- *The view follows only creatures you can see* (SetCreatureFacing, DisplayMapViewCentered): Curse adds a "map
  visible" switch, on at a turn's start for party members and for foes whose icon is on screen (combatai also sets it
  when something is in range); while off, the view doesn't scroll to the actor and its turns and steps draw nothing.
  Pool always re-centres on the actor. Ours: for Curse, no scroll or drawing for a hidden foe.
- *A creature going down* (CreatureDowned): Curse plays the sound first, then flashes the two-frame death icon 9 times
  10 ms apart on the footprint cells in view (Pool one frame once, the sound after). The corpse rule as Pool (party
  members only; a stinking cloud kept). Ours: the 9-flash for Curse.
- *Display only* (SetCombatPalette, SetNoncombatPalette, BuildViewBuffer): Tandy palette registers added; the full
  redraw's tile-draw flag differs (unsure what it does). Ours: as now.
- As Pool: icon footprints, view coordinates and the 7x7 view clamp, the cursor, cell and creature lookups, the view
  bounds, the icon-visible test, scrolling, a creature's cell, size and slot, the arena's edges (50x25).
- *Worth a DOSBox look first:* a foe acting out of sight (does the view stay?); a member knocked down (the flashing
  icon) (both seen below); a 1x1 member walking through a Stinking Cloud (seen below, settled in main chat 174).
- **Seen in DOSBox (main chat 172, the royal guards' fight, lab `data/c172/fs/`):** *the view stays on the party while
  foes act out of sight*: every view change saved through two rounds (`vlook.py`, 13 views): the guards walk in at the
  view's top edge and the view never moves to one still off it (guards moved, MOVE/ATTACK on the bottom line, the view
  unchanged); in the earlier fights the guards likewise appeared only as they came near. *A member knocked down*: three
  falls (`s3`: MATHEW, MARK, TRAVIS poked to 2 HP; `guardall.py`): "<name> GOES DOWN AND IS DYING" with the skull
  icon on the member's cell, then the lying figure; "YOUR TEAMMATE IS DYING" on the bottom line. The 9 flashes 10 ms
  apart are too quick for the lab's screen polls (~70 ms): the skull frame seen each time, the count not.
  *A 1x1 member through a Stinking Cloud* (once; `s4`: PHILIPPE, magic-user 1, with the cloud memorized, cast at a cell
  two left of the party, 2x2): SHARA stepped into a cloud cell (no text: the save made, 1 movement as open ground),
  stepped out, and **the cloud cell she left was drawn again** (all four cells); stepping back in: "SHARA CHOKES AND
  GAGS FROM NAUSEA" and her turn ended there; she had no turn for the next round. A level-1 cloud was gone by then.
  *A second try (main chat 173, `s4` again, the cloud two left of PHILIPPE):* TRAVIS (1x1) stepped south into a cloud
  cell (MOVE LEFT 12 -> 4) and his turn ended there at once, the guards moving next (the failed-save case; the nausea
  line not caught between ~70 ms polls); the saved member stepping in and out is still owed a second look.
  *The saved case (main chat 174, `s4`, every member's poison save poked to 1 in memory: lab `data/c174/ps/cl*.png`):*
  PHILIPPE's cloud two left of TRAVIS (2x2, below-left of him); TRAVIS stepped down into it: "TRAVIS IS COUGHING"
  shown, MOVE LEFT 12 -> 11 and his move went on; he stepped back out (10) and **the cell he left was drawn again**, all
  four cells (as SHARA's, chat 172: a second look); in again: "TRAVIS STARTS TO COUGH", 10 -> 9, the move going on.
  As the rebuild: a made save prints "starts to cough" and, the first time only, "is coughing" (no items or casting
  that fight, AC 2 worse); a failed one "chokes and gags from nausea" (helpless 2-5). The first entry's "starts to
  cough" line wasn't read off the screen (it went by before "is coughing"). Settled: nothing owed here.

**explore** (main chat 170, 2026-11-30; a reading agent's lines, spot-checked: Knock on a wizard-locked door, Bash)
- *The locked-door menu* (ResolveMovement): on a wizard-locked door (kind 3) Curse offers Knock only when someone has
  Knock memorised, as on an ordinary locked door (Pool: whenever a magic-user is in the party; checked in the
  rebuild); Pick on a wizard-locked door still only clears Pick. Ours: `_locked_door` tests a Knock caster on both
  kinds for Curse.
- *A step that doesn't happen* (ResolveMovement): no bump sound when the party doesn't move (a wall, a failed or
  cancelled door try, Exit; Pool always plays it). Ours: no bump in Curse.
- *A door with nothing left to try* (ChangeBarrierImpassable): Curse returns at once, so the door stays a locked door
  (Pool turns it into a wall); the step just fails, silently. Ours: the door-to-wall change Pool only.
- *Bash on an ordinary locked door* (BashDoor): Curse adds Strength 19-25, which Pool's column leaves at no chance:
  19-20 open on 1-7 of a d8, 21 on 1-9 of a d10, 22-23 on 1-11 of a d12, 24 on 1-19 of a d20, 25 always (checked in
  the rebuild); the wizard-locked column as Pool. Ours: those cases for Curse.
- *The party has a class* (PartyHasClass): an active earlier class of a dual-class member counts (a former thief
  brings Pick). The memorised-spell search covers 84 slots (Pool 21). Ours: per game.
- *A step* (MovePartyForward3D): a 50 ms wait after the footstep; wrap, the door options reset and the time (a minute,
  a turn while searching) as Pool. Ours: the pause for Curse.
- *The command menu* (MapMainMenu): no wilderness branch (Pool's overland steps, the river stench and 12-hour steps
  are gone); AREA works on a no-automap map with a developer word on the command line; CAST, VIEW and ENCAMP put the
  highlight back on the first item. Ours: no wilderness in Curse.
- As Pool: LOOK (a turn, the search entry), SEARCH, turning, leaving the map, the Pick roll (d100 against Open Locks,
  healthy members, one try a door), Knock spending the spell, a door opened from both sides.
- **Seen in DOSBox (main chat 176):** Curse's only wizard-locked door (kind 3) is Tilverton's 12,5 east side (GEO2
  block 1; stored one-sided: stepping west from 13,5 walks through it). With PHILIPPE, magic-user 5, nothing
  memorised: "LOCKED. BASH PICK EXIT" (twice); with Knock (31) poked into his first memorised slot (+0x1E): "LOCKED.
  BASH PICK KNOCK EXIT". As the rebuild's rule (Pool offers Knock for any magic-user). Lab `data/c176/wl/` (`setpos.py`
  pokes the party's square, DS:7229).
- *Worth a DOSBox look first:* a step into a wall (silent? the lab can't hear DOSBox).

**view3d** (main chat 170; a reading agent's lines, spot-checked: the backdrop, the wall-set load)
- *The backdrop* (DrawBackdrop): on EGA the first horizon line goes (the sky runs to row 59, then the 2-row band, then
  the ground), then pictures from the SKY file (loaded at start off CGA: north sky, sun, horizon) drawn under an open
  sky (square event below 0x80) of light cyan: the sun facing east at hours 1-5, south at 3-5 and 13-15, west at
  13-18, moving with the hour; the north-sky picture facing north; the horizon picture always. Ours: for Curse,
  `dungeon_view.gd`'s backdrop drops that line and adds the three pictures by facing and hour.
- *Wall sets* (LoadWallSet): a block of several sets loads 8x8 symbol sets block x 10 + n with no special case for
  block 0 (Pool's 101-103); the fatal message names the file. Ours: as now unless a Curse block 0 holds several.
- As Pool: the automap (11x11 window, the symbols, the arrow), the wall, door and event readers (off the map: nothing
  in scripts 0 and 10, else wrapping), the render order, slices, the GEO load (1,026 bytes), the band colours.
- **Seen in DOSBox (main chat 176, Tilverton, the hour poked in the save; lab `data/c176/sun/`):** at 4,7 (an open
  square) at 04:11 the sun stands upper right facing east and left facing south, none facing west; at 13:11 none
  facing east, right of centre facing south, top left facing west; facing north the north-sky picture both times; no
  white line above the grey band. Only squares whose map byte is under 0x80 show the sky colour (0x4BFD): most of
  Tilverton's squares have bit 7 set and show the ceiling colour (0x4BFE = 9, white), and Tilverton's script sets the
  sky to light cyan (11) before hour 14 and black (8) from 14 (ECL2 block 1, 0x9D7E), so its afternoon sun shows only
  at hour 13.

**daxio** (main chat 170; a reading agent's lines, spot-checked: the missing file, the load)
- *Finding a file* (OpenWithRetry, FileExists): two configured folders tried in turn (the one that answered tried
  first next time); a file missing from drive C on shows "Couldn't find <name>. Check install." instead of a disk
  prompt. *A block* (LoadDax, DecompressDax): the format as Pool (9-byte entries, the run-length code, "tempsize" over
  36,000); the sound paused for the load. Saving clears old files first and refuses the game disk on A or B. Ours: as
  now.
- As Pool: memory rounding, strings and blocks, the row-24 prompt, the disk switch, file names cleaned to 8 capitals.

**blit** (main chat 170; a reading agent's lines, spot-checked: the header, the keys)
- *Pictures* (LoadPic, ExpandPicFrames): the 17-byte header and frames as Pool; keys typed during a picture's load are
  dropped (Pool's dropper does nothing). The EGA mask is kept per plane (memory only); tiles and icons drawn by a
  routine per video mode, a clipped opaque frame at the view's left or right edge drawn with its rows out of step (the
  rebuild's notes; unsure). New: GrabPic (the map cursor's save-under), a Tandy palette call. Ours: as now
  (`ega_picture.gd`); keys typed during a load dropped in Curse.
- As Pool: the transparency mask, colour maps, video modes, mirroring, showing and flushing, recolouring, fills, the
  EGA palette rule.
- *Worth a DOSBox look first:* none (the loaders' tests decide); a combat icon clipped at the view's edge, if seen.

**postcbt** (main chat 170, 2026-11-30; a reading agent's lines, spot-checked: the monsters' items, the duel)
- *The duel's share* (DetermineLootExp): every Curse duel gives the duelist 100 XP a level of the highest class (Pool
  only the mirror duel; other Pool duels share out the loot). Ours: per game.
- *Monsters' items to the pile* (DetermineLootExp): Curse copies every item of every fallen foe, no 3-in-10 roll for
  an unpriced item and no limit of 8 (checked in the rebuild); a foe still OKAY gives nothing, as a running one. Coin
  XP, 400 a plus and the divisor as Pool. Ours: `spoils.gd` a Curse rule with no roll and no cap.
- *The +10% for prime requisites* (AwardExperience): a paladin with Strength and Wisdom over 15, a ranger with
  Strength, Intelligence and Wisdom over 15 (Pool: neither ever). Ours: both for Curse.
- *After a fight* (DetermineCombatResults, PostCombat): 19 fixed effects come off each member (Charm, Spiritual
  Hammer, Helpless, the clouds, Paralyzed, Sleep, Immobile among them) and every record is worked out again. A mirror
  duel spares the party only while someone lives; after it, dying and 0-HP unconscious members come back OKAY at 1 HP
  (Pool: dying becomes unconscious). Ours: per game.
- *The summary* (PostCombatSummary): a party that fled loses the whole pile, coins, items and the script's own
  treasure ("The party has fled.", 0 XP; Pool still offers the pile); a lost duel says "You have lost the fight." and
  sets the result cell to 0x80; "The party has won." whenever there were monsters, even all run off; "found Treasure!"
  only with none. Ours: per game.
- *The NPC's cut* (NpcTreasureShare): as Pool; the message says "her" for a female NPC. *DETECT on the loot menu*
  (LootMenu): a third spell id (77) counts too, all memorised slots searched, only an enabled member. Ours: per game.
- As Pool: TAKE / MONEY / ITEMS and Home / End, the coin rates, the monsters-defeated count, defeat's text, the
  per-fight cells reset.
- *Worth a DOSBox look first:* none left here (the unpriced items: seen below).
- **Seen in DOSBox twice (main chat 178, the royal guards' fight `fs/s2`, lab `data/c178/fx/itm10.py` and `pile.sh`):
  every unpriced item of a fallen foe goes to the pile.** The lab copy's MON2 monster 0 given 10, then 9, copies of its
  own items with the value word (+58) at 0; one guard poked to 1 HP and felled on QUICK, the living ones set running in
  memory (`fx/fleet.py 7 won`): CONTINUE BATTLE NO, then TAKE, ITEMS listed **10** (frame `fx/pile10.png`), then **9**
  (`fx/pile9.png`, one page, no NEXT): every one, past Pool's 8, with no 3-in-10 roll; the running guards gave none
  (as the rebuild). Pool keeps an unpriced item only on 1d10 <= 3 while fewer than 8 are kept. Ours for Curse: as
  `spoils.gd` per game, above.
- **Seen in DOSBox twice (main chat 177, the royal guards' fight `fs/s2`, `fx/fleet.py`): a party that fled loses the
  pile.** One guard poked to 1 HP and felled on QUICK (dying: its items go to the pile), then every member set running
  (status 3, out of play) in memory: "THE PARTY HAS FLED. EACH CHARACTER RECEIVES 0 EXPERIENCE POINTS.", then the
  treasure menu **VIEW POOL EXIT, no TAKE** (twice). Control, the same fight with the four living guards set running
  instead: "THE PARTY HAS WON. EACH CHARACTER RECEIVES 28", then **VIEW TAKE POOL EXIT**. As the rebuild; ours: per
  game.

**temple** (main chat 170; a reading agent's lines, spot-checked: Heal)
- *HEAL, a new service* (CureWounds, HealMenu): 5,000 gold, the sixth entry (after CURE CRITICAL WOUNDS, before
  NEUTRALIZE POISON): HP to the maximum less 1d4, Blind, the six diseases and Feeblemind removed, Intelligence and
  Wisdom worked out again. Ours: `temple_screen.gd`'s entry for Curse, in that place.
- As Pool: every other service and price, "cast cure anyway", paying from the member then the pool, change in platinum
  and gold, "Not enough money.", the priest's word on leaving money.
- **Seen in DOSBox (main chat 170):** Tilverton's Temple of Gond (ECL2 block 1, 0,7): CURE BLINDNESS, CURE DISEASE,
  CURE LIGHT, SERIOUS, CRITICAL WOUNDS, HEAL, NEUTRALIZE POISON, RAISE DEAD, REMOVE CURSE, STONE TO FLESH; HEAL for
  MATHEW at full HP: "HEAL WILL ONLY COST 5000 GOLD PIECES." and PAY FOR CURE YES NO (no "cast anyway" question
  first), as the reading.
- **Seen in DOSBox three times (main chat 171):** HEAL sets HP to the maximum less 1d4 **even below what the member
  had**: MATHEW 46 of 49 -> 45, then 45 -> 46; MARK 48 of 51 -> 47 (lab `data/c171/heal/`: tilv with the HP and
  purse poked). The 5,000 is paid from the member, then the pool (MARK alone, 1,500: nothing paid, HP kept). A
  member barely hurt can lose HP for 5,000: a slip against the rule; **the Lead's (a), 2026-11-30 13:05: original-bugs
  C3**, fixed by default (HP = max(current, maximum - 1d4), the die still drawn), the original's with the bugs on.
- **Main chat 184, done:** the cure list per game (`content/curse/game.json` "temple": the ten with HEAL sixth, no EXIT
  line; Pool's list and EXIT line when a game gives none), HEAL as above (`TempleScreen._heal_all`: the d4 after the
  payment, HP not while diseased nor for the dead; Blind, the diseases and Feeblemind's 68 lifted; Intelligence and
  Wisdom not worked out again yet), the lit line in inverse. **Seen** (lab `data/c184/tmp1`): ours' list rows equal
  DOSBox's cell for cell but the frame's two dividers; check 688 MATCH (HEAL for MATHEW, 5,000 from his platinum).
  The lab's DOSBox shows "AURE BLINDNESS": `cwheel.py`'s 'A's land on the string in memory (START.EXE has "Cure
  Blindness"): not the original's.

**shop** (main chat 170; a reading agent's lines, spot-checked: the price scale)
- *A price scale* (ShopBuyItemSelection, ShopBuyMenu): the script cell 0x7F6D scales every price: 1 divides by 16, 2
  by 8, 4 by 4, 8 by 2; 0x20, 0x40, 0x80 multiply by 2, 4, 8; any other value lists the base price, though buying then
  charges a leftover amount (15 in DOSBox). **Main chat 189:** ours scales by that cell for Curse (`ShopScreen.price_scale`,
  game.json shop.scale_cell), 15 charged at an unnamed scale with ORIGINAL'S BUGS on (C1); check 698.
- As Pool: the list, paying, "Not enough Money.", change, OVERLOADED before paying, the menu, Home / End.
- **From Curse's scripts (main chat 170, every block's disassembly):** the scale written before each shop: Tilverton's
  General Store and the Weaponers of Cormyr (ECL2 block 1) 16, which the buy routine doesn't name (the list shows the
  base price; the charge is whatever the routine's price held: a DOSBox purchase decides); 64 (x 4) in ECL1 blocks 80
  and 81 and Zhentil Keep's three shops (ECL4 block 32); 32 (x 2) at the small magic shop (ECL4 block 37); 8 (half
  price) at the general store's discount (ECL5 block 49).
- **Seen in DOSBox twice (main chat 170):** at Tilverton's General Store (scale 16) the list shows SILVER MIRROR 25
  and 1 FLASK OF OIL 20; MATHEW (500 gold, 77 platinum: 885) bought the mirror and was left 174 platinum (870), then
  the oil and 171 platinum (855): **15 charged each time, whatever the list says** (the buy routine's unset price; the
  change all in platinum). An original's slip: docs/original-bugs.md C1 (the Lead, 12:39: fixed by default).
- **Seen in DOSBox twice each (main chat 171):** the Weaponers of Cormyr (scale 16) lists base prices (BATTLE AXE 5,
  CLUB 1) and takes 15 for each (MATHEW 171 -> 168 -> 165 platinum): the same slip (original-bugs C1). Zhentil Keep's
  "WHA'CHU WANT?" shop (ECL4 block 32, 9,4; scale 64) lists x 4 (SILVER MIRROR 100, 1 FLASK OF OIL 80) and charges
  the listed price (885 -> 805 -> 705 gold's worth, change in platinum), as the reading.

**textrend** (main chat 170, 2026-11-30; a reading agent's lines, spot-checked: the typing delay, the pause)
- *Typing delay in message windows* (DisplayMessageWindow): with the typing delay on, Curse waits game speed x 3 ms a
  character (Pool x 10; checked in the rebuild); word wrap, punctuation kept with its word, the window and paging as
  Pool. Ours: the per-character time per game.
- *Next page of a long message* (DisplayMessageWindow): after "Press any key to continue" Curse drops keys typed ahead
  before clearing the window (Pool's flush returns at once, so a typed-ahead key reaches the next prompt). Ours: drop
  buffered keys after a page key in Curse.
- *Timed pause with no key read* (PauseOnly, behind PrintAndPause): game speed x 100 ms (Pool x 225; checked in the
  rebuild). Ours: the 0.225 factor becomes 0.100 for Curse where its caller is this pause (an ECL DELAY may differ;
  unsure).
- *Text paper colour* (RenderChar and every printer): Curse draws a character with ink and paper colours (Pool's paper
  always black); spaces "in a colour" become solid blocks; every caller passes black paper except the menu highlights
  (menucore). Ours: text drawing takes a background colour.
- *Line input* (ReadString): as Pool (keys ' ' to 'z' echoed in white, Backspace, Enter or Escape ends, Escape keeps
  the text, uppercased); Curse also ends at once in its demo. *The clock* (GetTicks): Pool's 16-bit overflow in the
  minutes part fixed (Pool's timeouts can jump inside an hour). Ours: as now.
- As Pool: the EGA reset, pages, rectangle fills and clears, the font (8X8D1 block 201), row 24's prompts,
  ReadNumber's six digits (65536 still wraps to 0), the bounds checks.
- *Worth a DOSBox look first:* a long message's time a character at a known speed; a key typed ahead during a page
  pause (dropped?).

**menucore** (main chat 170; a reading agent's lines, spot-checked: Enter, the highlight)
- *Enter at a bottom-line menu* (MenuHorizontal): where Enter is allowed, Curse returns the highlighted item's hot key
  (checked in the rebuild), so ',' / '.' then Enter acts as typing that item's letter; an empty menu returns Enter.
  Pool returns Enter itself and leaves it to the caller. Ours: Enter picks the highlighted item in Curse.
- *Highlight colours* (MenuHorizontal, MenuVertical): the highlighted item or list line drawn in inverse (black on the
  highlight colour; Pool the highlight colour on black); hot-key letters and the rest as Pool. Ours: inverse highlight
  for Curse.
- *The party cursor blinks on the overland map* (MenuHorizontal): new in Curse; while a bottom-line menu waits on the
  overland picture, the cursor shows at 0.30 s, hides at 0.80 s, then 0.50 s shown / 0.30 s hidden; hidden when the
  menu ends. Ours: for Curse's overland.
- *List paging* (MenuVertical): a list that fits the window resets its top row to the first line (Pool can keep a
  stale top from a longer list). Ours: the reset for Curse.
- As Pool: items split at digits and capitals, ',' and '.' wrapping, hot keys, Space, Escape, keypad digits and '\' as
  extended keys, the timeout and its default, the idle animation, Yes/No defaulting to No, Home / End one line, PgUp /
  PgDn and P / N a page, Next / Prev / Exit added.
- **Seen in DOSBox twice (main chat 170):** the highlighted line in inverse, black on white (PICK RACE's HUMAN, PICK
  CLASS's MAGIC-USER; on the bottom line VIEW's items and the scroll list's CAST); Enter picks the highlighted item
  ('.' to DROP then Enter opened DROP's coin menu; ',' to TRADE then Enter opened "TRADE TO?").
- **Seen again (main chat 170):** at the camp menu with VIEW highlighted, '.' moved it to MAGIC and Enter opened
  MAGIC's menu; at QUIT TO DOS YES NO, '.' moves the highlight onto YES (Enter would quit).

**pathing, maptiles, mapcurs** (main chat 170, 2026-11-30; a reading agent's lines, spot-checked: the walker, the tile slots)
- *pathing* (NextPathStep, PathFind, WalkLine, BuildTargetList): the line walker rewritten (an error term from 0
  against the long side; x-major also when the sides are equal) picks the same squares and costs (2 straight, 3
  diagonal) on every line; line of sight, range (range x 2 + 1), the target list and its sort as Pool. Ours: as now.
- *maptiles* (Load24x24Set, Copy2DTile): a 24x24 set loads a given block and tile count (start slots to 48); Curse's
  combat sets: dungeon 25 tiles or wilderness 33 at slot 0, the random-combat set's 6 at slot 34 (Pool 24 or 33, then
  5); the copy protection's runes 26 + 22. Tiles still draw solid; icons as Pool; keys typed during a load dropped.
  Ours: Curse's counts as content.
- *mapcurs* (new: SetCursorPosition, DrawCursor, RestoreCursorBackground): the overland's blinking 8x8 cursor
  (menucore above), its cell from two 32-entry tables by the location number the script keeps at 0x4CA1, shown only on
  the overland picture (not a village), the background saved under it. Ours: the overland mode for Curse (content
  tables).
- *Worth a DOSBox look first:* none left here (the overland cursor's blink: seen at the green-robed group's menu, main
  chat 193, blink.py: about 0.3 s off, then 0.5 s white and 0.3 s off, as ours' game.json blink_ms).

**gameio, gameinit, gameboot, intro, copyprot** (main chat 170; a reading agent's lines, spot-checked: the speed, the start square, the key discards, the abyss)
- *Keys* (ReadGameKey, PollGameKeys, DiscardPendingKeys): during waits Curse takes one waiting key through the reader
  (so Ctrl-S works and the key is used up; Pool's poll does nothing); a discard empties the whole buffer (Pool takes
  one key); the demo reads without waiting; with STING, Ctrl-D logs to debug.txt and Ctrl-Z writes the members'
  effects (Pool's Ctrl-D: an HP debug line). Ours: Curse's discards.
- *A new game* (InitializeGame, ResetGameState): speed 4 (Pool 1); the first start square 7,13 facing north (Pool 15,1
  west), after a reset facing east; the script loads at 0x8000; Num Lock turned on; the sky pictures loaded off CGA
  (no wilderness tiles); after a game ends Curse resets and goes back to the party menu (Pool quits). Ours: per game.
- *Start-up* (gameboot): a missing CURSE.CFG asks the adapter, the sound and the save path and writes the file; "TANDY
  1000 USERS - Make sure NUMLOCK is on." for 2 s at every start. Ours: none.
- *The introduction* (Introduction, DelayOrKey, Credits): title 1 for 5 s (then the rest only with the full
  introduction): title 2 with title 3 over it for 10 s, title 4 with the intro song for 10 s, the credits for 10 s; no
  lightning; each wait drops the keys before and after (one key skips one screen; in Pool the cutting key stays in the
  buffer). After it a title menu with Play Demo (the demo starts itself after a timeout, at speed 9). Ours: Curse's
  intro from content; the demo left out unless decided.
- *The code wheel* (CopyProtection): one Espruar rune of 26, one Dethek of 22, one of 3 paths and one of 6 rings; the
  answer one character; 3 tries, then "An unseen force hurls you into the abyss!" and quit (Pool quits silently);
  asked after the title menu. Ours: as decided for Pool.
- **Seen in DOSBox (main chat 170):** a new party's first game: the start room at 7,13 E (the script's square), ALTER
  SPEED shows "GAME SPEED = 4".

**ending, border, portrait, mapview** (main chat 170; a reading agent's lines, spot-checked: PROGRAM 8, the frames, the portrait)
- *The ending* (WinGame, PROGRAM 8): six screens of text (five wait for a key), PIC blocks 74, 75 and 77 (the last
  tinted, (10 - speed) x 2 times), the Knights' portrait, BIGPIC 122 and "'You have won!'"; then fireworks until a
  key; PROGRAM 8 sets 0x4CFD = 255, opens the training hall to every class free, heals and revives everyone, shows the
  party menu (BEGIN refused), asks "You've won. Save before quitting?" and quits (Pool's play goes on). Ours: Curse's
  ending from content and PROGRAM 8's rules.
- *Frames* (border): seven fixed full-screen layouts drawn cell by cell from glyph tables (joins and crossings their
  own glyphs; outer set from symbol 286, inner from 276); the walking screen's rules on row 16 and column 16, combat's
  on columns 0, 22, 39 and row 22 (row 23 blank); new layouts for the overland, memorise, credits and the title. Ours:
  `game_screen.gd`'s frame per game, from content tables.
- *Portraits* (portrait): none on the character view or at creation (the icon editor instead); HEAD / BODY still for
  script pictures and the ending; new big pictures (BIGPIC, the overland); with animations off a PIC loads its first
  frame only; Pool's 4-frame cap on PIC 1 gone; the script's 0x4CFF byte tints pictures. Ours: per game.
- *The map view* (mapview): no wilderness tiles or party icon; off the 3D view only the overland picture is redrawn,
  with mapcurs's cursor; Curse's sky table has red and green at 2 and 5 (Pool light red, light green; unsure). Ours:
  the overland mode.
- **Seen in DOSBox (main chat 177, Tilverton 4,7 facing east at 04:01 and 04:21, an open square; lab `data/c177/fx/`
  sky2.png, sky5.png, sky11.png):** Tilverton's step script writes the sky index each step (ECL2 block 1, 0x9D7E), so
  its literal 11 was changed in memory (`fx/eclpatch.py`) and the party stepped onto the square: **index 2 drew the sky
  red (EGA 4, pixel 170,0,0), index 5 green (EGA 2, 0,170,0)**, as Curse's table; index 11 light cyan (85,255,255).
  **The sun is drawn only under the light cyan sky** (none at index 2 or 5; with 11 it stood upper right at 03:41), as
  the rebuild (View3D's sun: map byte under 0x80 and a light cyan sky). Ours for Curse: the sky table per game.

**sounddrv, sym8x8, ecltrace, wilds, debug, heaperr** (main chat 170; a reading agent's lines, spot-checked: the auto-stop, the symbol range)
- *Sounds* (SoundCommand, StartSound): no auto-stop: every sound plays its whole score (Pool silences 0.1 s after most
  sounds); the same ids for the same events (2 spell bolt ... 11 Fireball), 13 the intro song, 5 also on a failed code
  wheel; the driver paused around every overlay load. Ours: Curse's sounds play out; the song data from Curse's
  driver.
- *8x8 symbols* (Put8x8Sym): the fifth set runs to 295 (Pool 286). Ours: the wider set.
- *Gone or developer only:* ecltrace (opcode names to debug.txt under STING), wilds (Pool's tiled wilderness and its
  nine flagged places; Curse's overland is a picture with a cursor), debug (Pool's STING HP line), heaperr as Pool.
  Ours: the tiled wilderness Pool only.

## Checklist by unit (first pass; units with the most to read first)

Counts only: the routines' names stay in the lab (`data/c167/cc/units.md`, `rcmp.tsv`), as the reconstructions' own
identifiers aren't carried into this repo; a line under "Read" names the routine it read as a reference, as our code's
comments do.

- **effhndlr** (126 in Pool, 131 in Curse; **read**, main chat 169): 0 alike in text, 45 changed, 86 new, 81 gone.
- **magic** (73 in Pool, 116 in Curse; **read**, main chat 169): 0 alike in text, 18 changed, 98 new, 55 gone.
- **eclvm** (55 in Pool, 59 in Curse; **read**, main chat 168): 3 alike in text, 42 changed, 14 new, 10 gone.
- **charhlp** (51 in Pool, 52 in Curse; **read**, main chat 168): 0 alike in text, 41 changed, 11 new, 10 gone.
- **cbtacts** (38 in Pool, 44 in Curse; **read**, main chat 168): 0 alike in text, 21 changed, 23 new, 17 gone.
- **camp** (22 in Pool, 30 in Curse; **read**, main chat 168): 0 alike in text, 20 changed, 10 new, 2 gone.
- **eclmenu** (32 in Pool, 33 in Curse; **read**, main chat 169): 2 alike in text, 29 changed, 2 new, 1 gone.
- **fxengine** (23 in Pool, 29 in Curse; **read**, main chat 169): 1 alike in text, 21 changed, 7 new, 1 gone.
- **viewchar** (20 in Pool, 27 in Curse; **read**, main chat 169): 0 alike in text, 20 changed, 7 new, 0 gone.
- **combatst** (22 in Pool, 24 in Curse; **read**, main chat 168): 1 alike in text, 18 changed, 5 new, 3 gone.
- **blit** (19 in Pool, 30 in Curse; **read**, main chat 170): 5 alike in text, 14 changed, 11 new, 0 gone.
- **cbtmap** (22 in Pool, 23 in Curse; **read**, main chat 170): 1 alike in text, 21 changed, 1 new, 0 gone.
- **money** (21 in Pool, 22 in Curse; **read**, main chat 169): 0 alike in text, 21 changed, 1 new, 0 gone.
- **textrend** (19 in Pool, 22 in Curse; **read**, main chat 170): 1 alike in text, 17 changed, 4 new, 1 gone.
- **chargen** (18 in Pool, 19 in Curse; **read**, main chat 169): 0 alike in text, 16 changed, 3 new, 2 gone.
- **saveload** (13 in Pool, 19 in Curse; **read**, main chat 169): 0 alike in text, 11 changed, 8 new, 2 gone.
- **menucore** (19 in Pool, 20 in Curse; **read**, main chat 170): 1 alike in text, 18 changed, 1 new, 0 gone.
- **daxio** (17 in Pool, 19 in Curse; **read**, main chat 170): 3 alike in text, 13 changed, 3 new, 1 gone.
- **combatai** (14 in Pool, 15 in Curse; **read**, main chat 169): 0 alike in text, 13 changed, 2 new, 1 gone.
- **classcal** (4 in Pool, 13 in Curse; **read**, main chat 169): 0 alike in text, 2 changed, 11 new, 2 gone.
- **gametime** (14 in Pool, 15 in Curse; **read**, main chat 169): 0 alike in text, 14 changed, 1 new, 0 gone.
- **combat** (13 in Pool, 13 in Curse; **read**, main chat 169): 0 alike in text, 12 changed, 1 new, 1 gone.
- **explore** (13 in Pool, 13 in Curse; **read**, main chat 170): 0 alike in text, 12 changed, 1 new, 1 gone.
- **view3d** (12 in Pool, 12 in Curse; **read**, main chat 170): 0 alike in text, 11 changed, 1 new, 1 gone.
- **postcbt** (11 in Pool, 12 in Curse; **read**, main chat 170): 0 alike in text, 11 changed, 1 new, 0 gone.
- **temple** (11 in Pool, 12 in Curse; **read**, main chat 170): 0 alike in text, 11 changed, 1 new, 0 gone.
- **ending** (3 in Pool, 10 in Curse; **read**, main chat 170): 0 alike in text, 2 changed, 8 new, 1 gone.
- **sounddrv** (10 in Pool, 8 in Curse; **read**, main chat 170): 2 alike in text, 3 changed, 3 new, 5 gone.
- **border** (3 in Pool, 8 in Curse; **read**, main chat 170): 0 alike in text, 1 changed, 7 new, 2 gone.
- **portrait** (9 in Pool, 11 in Curse; **read**, main chat 170): 2 alike in text, 6 changed, 3 new, 1 gone.
- **mapview** (5 in Pool, 5 in Curse; **read**, main chat 170): 0 alike in text, 1 changed, 4 new, 4 gone.
- **pathing** (7 in Pool, 8 in Curse; **read**, main chat 170): 1 alike in text, 6 changed, 1 new, 0 gone.
- **maptiles** (5 in Pool, 6 in Curse; **read**, main chat 170): 0 alike in text, 5 changed, 1 new, 0 gone.
- **gameio** (4 in Pool, 5 in Curse; **read**, main chat 170): 0 alike in text, 4 changed, 1 new, 0 gone.
- **shop** (4 in Pool, 5 in Curse; **read**, main chat 170): 0 alike in text, 4 changed, 1 new, 0 gone.
- **gameinit** (1 in Pool, 3 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 3 new, 1 gone.
- **mapcurs** (0 in Pool, 4 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 4 new, 0 gone.
- **intro** (3 in Pool, 3 in Curse; **read**, main chat 170): 0 alike in text, 3 changed, 0 new, 0 gone.
- **sym8x8** (2 in Pool, 3 in Curse; **read**, main chat 170): 0 alike in text, 2 changed, 1 new, 0 gone.
- **copyprot** (1 in Pool, 2 in Curse; **read**, main chat 170): 0 alike in text, 1 changed, 1 new, 0 gone.
- **ecltrace** (0 in Pool, 2 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 2 new, 0 gone.
- **wilds** (2 in Pool, 0 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 0 new, 2 gone.
- **debug** (1 in Pool, 0 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 0 new, 1 gone.
- **gameboot** (0 in Pool, 1 in Curse; **read**, main chat 170): 0 alike in text, 0 changed, 1 new, 0 gone.
- **heaperr** (1 in Pool, 1 in Curse; **read**, main chat 170): 0 alike in text, 1 changed, 0 new, 0 gone.
