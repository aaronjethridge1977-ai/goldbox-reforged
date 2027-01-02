class_name EclVM
extends RefCounted
## Runs Gold Box ECL event scripts.
##
## Memory is a flat 64 KB byte array, as in the original: the script is loaded at 0x9900,
## game state lives at fixed addresses (see the constants below). Operands that name a
## memory address read and write a byte (types 0x01, 0x05) or a 16-bit word (0x03).
##
## The VM runs until the script exits, or pauses for a menu choice. Output (text, picture,
## menu, notices for features not built yet) is collected for the caller to show.
##
## Behaviour of each opcode follows the ssi-engine project's documentation; game features
## that don't exist yet here (combat, shops, treasure...) are reported, not performed.

# --- memory map (Pool of Radiance) ---
const PARTY_X := 0xC04B
const PARTY_Y := 0xC04C
const PARTY_DIR := 0xC04D       # 0 north, 1 east, 2 south, 3 west
const WALL_AHEAD := 0xC04E      # wall type on the side being faced
const SQUARE_INFO := 0xC04F     # current square's info byte (low 7 bits: event number)
const CLOCK_HOUR := 0x49C9      # scripts treat >= 14 as night
const SKY_OUTDOORS := 0x49FD
const SKY_INDOORS := 0x49FE
const MOVEMENT_BLOCK := 0x6DC9  # 255 = the move is refused
const PICTURE_HEAD := 0x6DE1    # head portrait for the next PICTURE (255 = plain picture)
const COMBAT_RESULT := 0x6DC7
const DEFEATED := 0x6DC8        # monsters the last fight put down (main._on_event_fight_finished)
const MORALE_BASE := 0x6DC6     # the encounter's morale (scripts write it before COMBAT; 99 = steady)
const AMBUSH := 0x6DCB          # surprise: 1 the party is surprised, 2 the monsters (SURPRISE)
## The approach's maximum and distance: the original's game state [0x49D6] +0x580 / +0x582, which are
## these ECL cells (one word a cell from 0x6B00). SPRITE_START and ENCOUNTER_MENU write both (GAME.OVR
## 0x111F-0x116C, 0x2C89-0x2D6C), SPRITE_ADVANCE takes 1 off the distance (0x1564), COMBAT caps it by
## the open squares ahead (0x2549-0x2568) and places the monsters there (0xE015). Scripts read them as
## an ENCOUNTER_MENU's maximum (7:17's kobold waves: SPRITE_START 0,2,0 then ENCOUNTER_MENU 0, [6DC0]).
const APPROACH_MAX := 0x6DC0
## Pools (game.json approach_cells; Combat 243): the approach's distance and its limit live in bank 0 (engine 0xD036 and
## 0xD037, ECL [0037] / [0038]), kept in the save, and a COMBAT with no SPRITE_START of its own reads the distance left
## there (Talonius' Pools types.pas encounterDist / encounterDistLimit, eclvm.pas EclSetupMonster and the COMBAT step,
## read only; DOSBox combat243 e7-e10: Myth Drannor's elf, CHARGE from H_p194_md_door with [0037] 2, the RAKSHASA RAJAH
## out of sight two squares off; ours, with the session's 0, beside the party). Other games: Pool's 0x6DC1 / 0x6DC0.
static func approach_at() -> int:
	var c := String(GameData.game().get("approach_cells", {}).get("distance", ""))
	return c.hex_to_int() if c != "" else APPROACH_DISTANCE


static func approach_max_at() -> int:
	var c := String(GameData.game().get("approach_cells", {}).get("max", ""))
	return c.hex_to_int() if c != "" else APPROACH_MAX


static func approach_in_bank() -> bool:
	return GameData.game().get("approach_cells", {}).has("distance")
const APPROACH_DISTANCE := 0x6DC1
const SHOP_FLAG := 0x6E6C       # 1 = the next COMBAT opens the treasure list as a shop
const ALLY_ATTACKED := 0x6E33   # 1 = a player answered YES at ATTACK ALLY in this fight (chat 17)
const TEMPLE_FLAG := 0x6DE2     # 1 = the next COMBAT opens a temple (New Phlan's temples)

const LEAVING_MAP := 0x6DD5    # 1 while a step would leave the map (on-move moves to the next area)
const FILE_SET := 0x6E12        # data set (ECLn, GEOn, ...) of the block the next NEW_ECL loads
const AREA_MAP_ID := 0x49C5     # the map LOAD_AREA_MAP loaded (scripts test it)
const PREVIOUS_X := 0x49F0      # the square the party stood on before its last step
const PREVIOUS_Y := 0x49F1      #   (scripts put the party back there: "you are pushed back")
const PARTY_SIZE := 0x6E3E     # how many are in the party (the finale's vote, hirelings' room)
const TRAINING_MASK := 0x6DA8   # class bits the training hall's room trains (read by PROGRAM 0)
# The wilderness (see OverlandMap): the party's square, and its heading as the on-move
# script reads it (8-way: 0 north, 2 east, 4 south, 6 west; the original keeps the
# party's facing there, doubled).
const OVERLAND_X := 0x49C3
const OVERLAND_Y := 0x49C4
const OVERLAND_HEADING := 0x033D
const VIEW_3D := 0x49E6         # 1 on entering an area; the bands' scripts clear it for their wilderness view
## Curse's overland (main chat 192): the 3D-view cell as the screen was last drawn, while a script's write to the cell
## waits for a redraw: the original keeps the screen until a CLEAR_BOX, a PICTURE or a NEW_ECL (DOSBox, Yulash's SEARCH
## AREA, ECL1 0x82FF: 0x4BE6 = 1, then "YOU ENTER THE PIT." over the overland picture). -1: the screen follows the cell.
var view_held := -1

enum State { IDLE, RUNNING, MENU, WAIT, SHOP, COMBAT, DONE, NEW_ECL, ERROR, TEMPLE, PROGRAM, INPUT, VAULT }

var mem := PackedByteArray()
## The high bytes of the 16-bit cells (see is_cell), by address; only those not 0. `mem` holds
## the low byte, so the engine's byte reads see what they always saw.
var hi := {}
var ecl: EclScript
var state := State.IDLE
var pc := 0                      # offset into script.code
## The current map's info byte for a square (set by main), for CALL 0x2C90.
var square_info: Callable
var wall_info: Callable   # (x, y, facing) -> the wall on the script's map (main: CALL 0xC01E / 0xC018)
var stack: Array[int] = []
var compare := 0
## The original keeps six flags (DS 0x6F78-0x6F7D: EQ NE LT GT LE GE); COMPARE, AND and OR set all six
## from two numbers (GAME.OVR 0x8DBE), `compare` here; COMPARE_AND and FIND_ITEM clear them and set only EQ
## or NE, so IF_LT .. IF_GE are then false (chat 62).
var compare_eq_only := false
var _prev_op := ""         # the op run before (SPELL reads what its handler left: chat 62)

# Output since the last clear_output()
var text := ""                   # accumulated message text
var msg_log: MessageLog = null   # P58 (QoL): every script text kept for the message log (main sets it)
var text_changed := false        # set by PRINT/PRINT_CLEAR (including clearing to "")
## Texts to record when shown ("A:B ADDR": the area's block_key and the PRINT's address; main sets
## them from QuestLog.shown_keys(): City Hall's offers that set no flag; Q11, chat 39), and those
## shown so far ("A:B ADDR" -> true). Ours' addition, kept in the companion / quick save; the
## original keeps no such record. Nothing in the game reads it.
var watch_texts := {}
var shown_texts := {}
var picture := -1                # last PICTURE id (255 = cleared), -1 = untouched
var picture_head := 255
## A figure approaching in the 3D view: sprite id (-1 none), distance 2 far .. 0 close,
## and the portrait it turns into once close (picture id, head id or 255).
var sprite_id := -1
## The original's eclGraphics / spriteShown (Talonius' Pool and Curse EclPicture, read only): a picture or a figure shown
## since PICTURE 255 or SPRITE_OFF last redrew the view. PICTURE 255 redraws the view only when it is set (main chat 199,
## check 744, DOSBox: the glen's red web, RETREAT moves the party back with PICTURE 255 and the web's view stays).
var gfx_shown := false
var sprite_distance := 0
## Chat 114: a picture is up (the original's DS:0x84C9: set by PICTURE n and by a figure that became its picture,
## cleared by PICTURE 255 and when the script stops, GAME.OVR 0x159C / 0xD47). While it is, a figure at a distance
## isn't drawn at all (GAME.OVR 0x7A21 skips the sprite, 0x7A4B): the view a CALL 0x2C90 drew stays as it is
## (DOSBox: 6:28's tour, after the commandant's PICTURE 50 the guard's SPRITE_START 16, 1, 6 at the barracks, the
## watch towers and the quarters shows nothing; ours drew the guard). The figure's distance still counts.
var picture_up := false
## Pools (picture_blocks_monster): a NEW_ECL since the last PICTURE or SPRITE_START cleared the monster flags (Talonius'
## Pools eclvm.pas EclNewEcl zeroes them, read only) with the picture still drawn (main chat 326).
var _mon_flags_clear := false
## Curse (game.json "picture_drops_keys"): a PICTURE that loads (a portrait, a big picture, a PIC animation not already
## loaded) drops the keys typed ahead (Talonius' Curse portrait.pas LoadAnimation, LoadPortraitBufs and blit.pas LoadPic
## end with GameIo.DiscardPendingKeys, read only; DOSBox, main chat 198: an Enter typed during the Cave's corridor walk
## was gone at Dexam's PRESS ENTER, and one typed while the temple's GO WITH THEM loaded the Shrine). Main drops its
## type-ahead when keys_dropped is set. pic_loaded: the PIC animation up (-1 none; NewEclDone frees it).
var keys_dropped := false
var pic_loaded := -1
var figure_kept := false          # Curse: the figure at distance 0 stays a figure (main's DELAY end too)
var sprite_starts := 0           # SPRITE_STARTs run so far (main: a figure started after a fight stays)
var sprite_started := false       # a SPRITE_START ran: main closes the AREA map (taken and cleared by main)
var hostile_dirs := 0             # SPRITE_START's fourth operand (Death Knights, Pools: the ways the foes come from; kept to the next START)
var figure_head_shown := -1      # the head the last figure drew as its picture (Curse's rule in _arrived)
var sprite_hidden := false
## Monsters loaded for the next COMBAT: [[monster id, count, picture id], ...].
var monsters: Array = []
## Each creature LOAD_MON loaded, in order: its 0x6C0C (0x80 fights for the party). LOAD_CHAR
## past the party selects them, as the original's list of players and monsters (Hassad's
## nomads, 7:17: LOAD_CHAR party size + n, 0x6C0C = 128).
var monster_teams: Array[int] = []
## Each loaded creature's morale (record +0x84) as a script wrote it through 0x6BB8, -1 untouched (Combat
## Chat 32: GAME.OVR 0x7F94 stores the value, less 0x32 over 0xB2, in the selected figure's +0x84; the
## tavern brawl's patrons get 178: own morale (0x32) x 2 = 100, so they fight on where 255 made them surrender).
var monster_morale: Array[int] = []
## Creatures loaded since the last CLEAR_MON (the original's DS:0x4435, GAME.OVR 0x1196): LOAD_MON stops
## at 63, and only CLEAR_MON sets it back to 0 (a fight's end doesn't).
var monsters_loaded := 0
var selected_creature := -1
## Encounter distance: the maximum from SPRITE_START, less one per SPRITE_ADVANCE.
var encounter_max := 0          # 0 until a SPRITE_START / ENCOUNTER (combat lane, Combat Chat 7: Player 5's Tyranthraxus from a save: the original places him and DIRTEN beside the party, 28,14 / 27,13, as distance 0 does)
var encounter_advances := 0
var sprite_picture := 255
var sprite_head := 255
var menu: Array = []             # menu item strings while State.MENU
## MENU_VERTICAL: its question and its items listed in the text area, one a line (lab, chat 13:
## Podol Plaza's "HOW WILL YOU PROCEDE?"); the walking screen's menu row stays empty.
var menu_vertical := false
var menu_question := ""
## Set by the game: the party (for PARTY_STRENGTH, PARTY_SKILL_CHECK and the encounter
## menu) and a Callable giving how many open squares lie ahead (0..2).
var party: Array = []
var open_ahead: Callable
## Main chat 226: set by the game, true when PIC block `id` isn't in the current disk's PIC file (Curse's
## pic_own_disk: the figure's arrival then pauses on PIC NOT FOUND instead of drawing; see SPRITE_ADVANCE).
var pic_missing: Callable
var pic_pause := false           # the PIC NOT FOUND pause: a WAIT that a key ends (main)
var _menu_kind := ""             # "", "encounter", "parlay", "who" or "press" (a key to go on)
const PRESS_TO_CONTINUE := "PRESS <ENTER>/<RETURN> TO CONTINUE"
## row24_left when a step's script runs: the walking menu the step left on row 24 (chat 117, DOSBox: 2:15's garden;
## the original types the square's text and waits its DELAY over AREA CAST VIEW ENCAMP SEARCH LOOK, AREA lit).
const WALK_MENU_LEFT := "\u0001WALK"
## row24_left while an encounter menu's own line types after its choice (P211): row24_words, row24_lit lit.
const ENC_MENU_LEFT := "\u0001ENC"
## The ops that wait for the text printed before them to type (see _exec).
const WAITS_FOR_TEXT := ["MENU_HORIZONTAL", "MENU_HORIZONTAL_BOX", "MENU_VERTICAL", "WHO", "ENCOUNTER_MENU", "PARLAY", "INPUT_NUMBER", "INPUT_STRING",
		"WAIT_KEY", "YES_NO"]
var _enc := {}                   # the ENCOUNTER_MENU's operands while it is open
var _enc_waited := false
## Characters PRINTed since the script last stopped, and those before the DELAY now running: the original types
## each one at game speed x 10 ms (START.EXE 0x7782) before a DELAY's own wait (main.gd _script_delay, P104).
var print_chars := 0
var delay_chars := 0
## A PRINT_CLEAR waits while the text it replaces "types" (no DELAY of its own), then clears (chat 107).
## Chat 118: DS:0x4A00, the printer's typewriter switch (START.EXE 0x777B waits game speed x 10 ms a character while it is
## set). The game's start sets it (GAME.OVR 0xE974; a load comes through the start), PRINT and PRINT_CLEAR set it for
## their text and clear it after (0x1763, 0x17DC), the encounter menu likewise (0x2C4F, 0x32E0); walking, AREA, VIEW,
## ENCAMP, LOOK and SEARCH leave it (DOSBox, polled). So a vertical menu's title types only until the first text after a
## load (5:3's gate from check 24's start: A DEEP VOICE CALLS DOWN, 'WHAT IS THE PASSWORD?' types 1.6 s, then the items;
## with 0x4A00 poked to 0 it comes at once, as 6:1's HOW WILL YOU RESCUE THE BOY? after its text).
var typewriter := true
var _title_keep = null           # the text a vertical menu's typing title stands over (null: no title wait)
var typing_wait := false         # BOTH SIDES WAIT. is up; the menu comes back after one DELAY (P106)
## P120 B (Jeremy, 2026-11-26 10:42): the typing wait before a menu, a question, an input or the walking menu (EXIT) runs
## at the game speed, as the original's (the text stays up under the menu); main.gd _script_delay.
var menu_wait := false
var _parlay_values: Array = []
var encounter_distance := 0      # squares between party and monsters, as the menu sees it
var notes: Array[String] = []    # things the engine would do but can't yet
var new_ecl := -1                # block id requested by NEW_ECL
var area_map := []               # last LOAD_AREA_MAP operands
var area_deco := []              # last LOAD_AREA_DECO operands
## Death Knights' one loaded wall set (game.json "wall_sets"; Combat Chat 210): a WALLDEF block of 15 walls by id, the
## saved game's byte 0xA08; -1 in the other games (their three LOAD_AREA_DECO slots).
var wall_set := -1
## The wilderness map, which band of it LOAD_AREA_MAP 4,4,0 / 5,5,0 / 6,6,0 last chose
## (0..2), and whether the party is out on it (false in a 3D area).
var overland: OverlandMap
var overland_band := 0
var on_overland := false
## Last TREASURE operands: coin amounts (copper, silver, electrum, gold, platinum),
## gems, jewelry, item list id (ITEM block; 255 = none).
var treasure := []
## The items a TREASURE with list 128+ made (TreasureMaker, at the TREASURE as the original,
## before the fight's dice); the treasure list shows them after the fight.
var treasure_items: Array[GameItem] = []
var treasure_maker: TreasureMaker = null
var error := ""
## PROGRAM n: hands over to a game screen (0 the party menu / training, 9 camp, 8 the end
## of the game, 3 the party is lost); the caller resumes with close_program().
var program := -1
## The character window: ECL addresses 0x6B00 + offset read and write fields of the selected
## party member (LOAD_CHAR, WHO), at the offsets the Gold Box engine uses:
##   0x00 name   0x18 constitution   0x20..0x70 the record's bytes 0x18..0x68 (writes only)
##   0x73 class (0x72 race is not read: a plain cell, as GAME.OVR 0x7C8F)   0x9B save vs petrification   0xA5..0xAC thief skills
##   0xB8 control (0 a player character, 128+ an NPC)   0xBB copper 0xBD electrum
##   0xBF silver 0xC1 gold 0xC3 platinum (16-bit)   0xD8 alignment
##   0x100 condition (1 able, 0x80 not, 0 no one selected; writing 0 dismisses an NPC,
##   who leaves at the next LOAD_CHAR with the high bit)   0x10C 0x80 computer-run /
##   0x81 against the party   0x11B movement   0x2B1, 0x2B4 the member's party index
##   0x2CF (0x6DCF) the parley bonus from charisma, which several PARLAYs add (GAME.OVR
##   0x7E78: CHA 3 0, 4 5, 5 10, 6 15, 7 20, 8-12 25, 13 30, 14 35, 15 40, 16 50, 17 55, 18+ 60).
## Anything else in that range is plain memory (0x6DA8, 0x6DC6, 0x6DE1... are game state).
const CHAR_WINDOW := 0x6B00
var selected := 0                # party index the window shows (-1: a figure past the party, selected_creature)
var tables: ClassTables          # set by the game (thief skills)
var party_changed := false       # an NPC joined or left: the game redraws the party
var duel := 0                    # CALL 0x8000 (1, the arena) / 0x8001 (2): the next COMBAT is a duel
var _dismiss := false
## Chat 114: the member whose name a script blanked (WRITE_MEM 0, [6B00]), as a party index (-1: none). The original's
## write goes to the record, but the party list on screen changes only at the next LOAD_CHAR's redraw (DOSBox: 3:0's
## SKULLCRUSHER SPEAKS, 'I MUST GO TO MY MASTER NOW.' types with his name in the list; ours showed an empty row
## while it typed). Reads see the blank name at once; the list keeps it until LOAD_CHAR.
var _blank_name := -1
## Chat 114: the member lit in the party list as the original last drew it: the pick when the script started, or
## the one a LOAD_CHAR with 0x80 (a redraw) points at. A LOAD_CHAR without it moves the window, not the list's
## highlight (DOSBox: 3:0's farewell types with THRENDER GRONE lit while the script has SKULLCRUSHER picked).
## main.gd lights it during a typing wait and at the script's menus (chat 128); WHO, Home / End and the screens set it.
var list_lit := -1
## Curse (rule exit_keeps_list): the member the list still shows after EXIT put the walking member back without a
## redraw (Talonius' Curse EclExit, read only; main chat 222, check 874, DOSBox: the tower's note leaves TOMAS, the
## last hit, lit over the walking menu while ALWYN is the selection). -1: the list shows the selection. The walking
## loop redraws the list only at Home / End and the other screens (explore.pas), so a move or a turn keeps it; any
## other key clears it (main.gd), and the next script starts from it.
var after_lit := -1
var arrival_list := false   # a NEW_ECL's init keeps the leaving script's list; its EXIT doesn't (main chat 238)
## Main chat 282 (DOSBox, Silver's hole into ECL2.64: NESSA lit by an Up on the madman's page, GARRET again on the walking
## screen once the arrival's square script ends; Talonius' Silver Blades and Pool eclvm.pas NewEclDone, read only: the
## current member saved as the new block's init starts, made current again after the init, the on-move and the square's
## script, unless one of them ran NEW_ECL): the member lit at the arrival (-1 none) and whether the square's script
## running is the arrival's (main.gd _arrival_square_event).
var arrival_pick := -1
var arrival_step := false

## Minutes the script moved the clock on (CLOCK); the game runs spell effects down by them.
var minutes_passed := 0
## NPC_ADD requests waiting for the game: [monster id, morale].
var npc_requests: Array = []
## The game's join (main.gd _add_npcs), run at NPC_ADD itself (Combat Chat 138, check 1063, DOSBox rk138g: Curse's 6.66
## dinner adds the rakshasa, then finds him by name with LOAD_CHAR and writes TIRSHEYA's name, NPC byte and side 0x80
## before its COMBAT; the original's ADD_NPC joins him at once, so he fights on the party's side as the 7th; ours
## joined him after the script stopped, past those writes, and fielded him with the monsters). Unset: the requests wait.
var npc_adder: Callable

var _menu_dest := {}             # operand the menu choice is written to
var _rng := RandomNumberGenerator.new()
## Dev only (--coverage=): records which instructions, branches and menu choices ran.
var coverage: ScriptCoverage = null
var moves := 0                   # main chat 231: counts start / choose / answer_input (the same pass: main's _pass_mem)
var block_key := ""              # "file:block" of the loaded script, for coverage
var _at := 0                     # offset of the instruction running now
var _menu_at := -1               # offset of the instruction whose menu is open


func _init() -> void:
	mem.resize(0x10000)
	_rng.randomize()


## Dev only (ShadowExplorer): a copy that can run on without touching this VM or the party
## (members are cloned); it records into `cov`.
func fork(cov: ScriptCoverage) -> EclVM:
	var f := EclVM.new()
	f.copy_from(self)
	f.square_info = square_info
	f.wall_info = wall_info
	f.open_ahead = open_ahead
	f.pic_missing = pic_missing
	f.tables = tables
	var copies: Array = []
	for m in party:
		copies.append((m as PartyMember).clone())
	f.party = copies
	f.coverage = cov
	return f


## Dev (M6 coverage runs): takes over `src`'s script state (memory, the running script, an
## open menu, its dice), keeping this VM's own party, coverage and callbacks. A coverage run
## puts the game back to a snapshot this way.
func copy_from(src: EclVM) -> void:
	mem = src.mem.duplicate()
	hi = src.hi.duplicate()
	watch_texts = src.watch_texts
	shown_texts = src.shown_texts.duplicate()
	ecl = src.ecl
	state = src.state
	pc = src.pc
	stack.assign(src.stack)
	compare = src.compare
	compare_eq_only = src.compare_eq_only
	_prev_op = src._prev_op
	menu = src.menu.duplicate()
	menu_vertical = src.menu_vertical
	menu_question = src.menu_question
	_menu_kind = src._menu_kind
	_press_queue = src._press_queue.duplicate(true)
	_page_runs = src._page_runs.duplicate(true)
	_box_runs = src._box_runs.duplicate(true)
	_print_rest = src._print_rest.duplicate(true)
	_blank_name = src._blank_name
	picture_up = src.picture_up
	gfx_shown = src.gfx_shown
	figure_head_shown = src.figure_head_shown
	figure_kept = src.figure_kept
	white_from = src.white_from
	text_colour = src.text_colour
	colour_runs = src.colour_runs.duplicate(true)
	_runs_text = src._runs_text
	_kept_colour = src._kept_colour.duplicate()
	row24_left = src.row24_left
	row24_words = src.row24_words.duplicate()
	row24_lit = src.row24_lit
	damage_page = src.damage_page
	killed_page = src.killed_page
	press_plain = src.press_plain
	place_blank = src.place_blank.duplicate()
	place_back_at_rest = src.place_back_at_rest
	sprite_hidden = src.sprite_hidden
	list_lit = src.list_lit
	after_lit = src.after_lit
	arrival_list = src.arrival_list
	_enc = src._enc.duplicate(true)
	_enc_waited = src._enc_waited
	print_chars = src.print_chars
	delay_chars = src.delay_chars
	typing_wait = src.typing_wait
	menu_wait = src.menu_wait
	typewriter = src.typewriter
	_title_keep = src._title_keep
	_menu_dest = src._menu_dest.duplicate()
	wall_set = src.wall_set
	_parlay_values = src._parlay_values.duplicate()
	encounter_distance = src.encounter_distance
	encounter_advances = src.encounter_advances
	encounter_max = src.encounter_max
	monsters = src.monsters.duplicate(true)
	monster_teams.assign(src.monster_teams)
	monster_morale.assign(src.monster_morale)
	selected = src.selected
	walk_selected = src.walk_selected
	_script_pick = src._script_pick
	selected_creature = src.selected_creature
	_input_dest = src._input_dest.duplicate()
	input_max = src.input_max
	input_numeric = src.input_numeric
	overland = src.overland
	overland_band = src.overland_band
	on_overland = src.on_overland
	ifc_state = src.ifc_state
	prev_ifc = src.prev_ifc
	block_key = src.block_key
	_at = src._at
	_menu_at = src._menu_at
	new_ecl = src.new_ecl
	area_map = src.area_map.duplicate()
	area_deco = src.area_deco.duplicate()
	_rng.state = src._rng.state


## Loads a script block and copies its code into memory at EclScript.BASE.
func load_script(block: PackedByteArray, key: String = "") -> void:
	block_key = key
	ecl = EclScript.decode(block)
	if EclScript.rule("script_bank_cleared"):
		# Curse's LoadEclScript clears the bank first (content/<game>/ecl.json rules; main chat 191, check 705).
		for i in OriginalSave.SCRIPT_BYTES:
			if EclScript.BASE + i < mem.size():
				mem[EclScript.BASE + i] = 0
	for i in ecl.code.size():
		if EclScript.BASE + i < mem.size():
			mem[EclScript.BASE + i] = ecl.code[i]
	init_mark = EclScript.rule("init_marks_redraw")     # Pools: see init_mark
	state = State.IDLE


## Address an entry point jumps to (0 on move, 1 on step/search, 2 rest, 3 rest
## interrupted, 4 init), as an offset into the code.
func entry_offset(index: int) -> int:
	var ins: Dictionary = ecl.instructions.get(index * 4, {})
	if ins.is_empty():
		return -1
	return int(ins.args[0].value) - EclScript.BASE


## The colour PRINT draws in now (text_colour): the cell ecl.json's rule print_colour names (a game address), 10 when
## it holds 0 or more than 15; -1 when the game has no such rule.
func _print_colour() -> int:
	var at := String(EclScript.rule_value("print_colour", ""))
	if at == "":
		return -1
	var c := read_byte(EclScript.to_engine(at.hex_to_int()))
	return 10 if c == 0 or c > 15 else c


## keep_text (Pools, rule new_ecl_keeps_text): the box's text stays as the printer left it, so the next block's PRINT goes
## on after it (see main.gd _init_and_arrive).
func clear_output(keep_text := false) -> void:
	# Main chat 313 (Pools, *seen*: pdlab from p175h_web_arrival, the Web's drider at 6,4: ECL1.85's yellow quote, then
	# NEW_ECL 83 with the text still up, frames wb1 k06-k07; Talonius' Pools eclvm.pas NewEclDone redraws the view, not
	# the box, read only): text kept on screen over a new block keeps its colours. The runs stay with the text they were
	# made for (colour_runs_of); the first colour is kept for a one-colour text (kept_colour_of). Ours drew it green.
	_kept_colour = [text, text_colour] if text != "" and text_colour >= 0 else []
	if not keep_text:
		text = ""
		white_from = -1
		text_colour = -1
	damage_page = false
	press_plain = false
	picture = -1
	menu = []
	notes = []
	new_ecl = -1
	error = ""


var running_entry := -1    # the entry point start() last ran (4: the init)


## Before an area's init (see arrival_hide).
func begin_arrival() -> void:
	_arrival_loads = 0
	pic_loaded = -1      # Curse's NewEclDone frees the animation before the new block's init
	backdrop_ground = 0x41
	backdrop_line = 9
	arrival_hide = -1
	arrival_at = []
	refresh_carry = true   # Silver's EclInit and NewEclDone (see refresh_carry)


func _arrival_load(bit: int) -> void:
	if _arrival_loads < 0:
		return
	_arrival_loads |= bit
	if _arrival_loads == 3:
		_arrival_loads = -1
		arrival_hide = read_byte(0x49FB)
		arrival_at = [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15, read_byte(PARTY_DIR) & 3]
		arrival_calls = redraw_calls


## Main chat 281 (Silver Blades): the status cells (game.json status_cells: x, y, facing) as a script run found them,
## the place line the walking screen drew before it; [] in a game without them. main.gd's _stale_status reads it.
var start_status: Array = []
## Main chat 282 (Silver Blades): the status cells as the step's own redraw drew them on the place line, before the
## step script ran ({"at": [x, y, dir], "status": [...], "draws": draws_seen}; {} when none). DOSBox (save G, the
## Mines' level 1, a step E onto the lift at 3,3: ECL2.49 0x8412 writes 0x4CFD-E 50 before YOU ARE ON THE WHEEL
## LIFT. ...; the line kept the stepped square "62,51 E" through the page, NO and the walking menu, as the walking
## loop draws the view after the on-move script and before the square's). main.gd _place_line holds it while the
## party stands there and nothing has redrawn since (a refresh CALL's line is place_drawn's).
var step_drawn: Dictionary = {}
var draws_seen := 0         # the place line's redraws so far: a refresh CALL, a fight (DOSBox, main chat 282: the lift's
                            # NEW_ECL 48, its menu, NEW_ECL 50 and LEVEL 5's page keep "51,50 E", the cells at 50,50)
## Main chat 283 (DOSBox, save G: the lift from level 8 to 9 and from 9 to 10, both into ECL2.51, and the temple
## level's 9 without the way open, THE WHEEL LIFT STOPS ABRUPTLY ... to level 8): the line drawn at the step onto the
## lift ("51,50 E", "50,50 W") still stands once the new level's page is done. NewEclDone runs the arrival's square
## script without the walking loop's redraw, so that run doesn't take the line again (step_drawn kept); ours took the
## cells as the new block's arrival found them (50,50; 49,50). main.gd _init_and_arrive sets it for a script's NEW_ECL.
var arrival_keeps_line := false


## Runs an entry point to completion or until a menu.
func start(entry: int) -> State:
	pos_dirty = false
	moves += 1
	var sc: Dictionary = GameData.game().get("status_cells", {})
	start_status = [] if sc.is_empty() else [read_var(String(sc["x"]).hex_to_int()),
			read_var(String(sc["y"]).hex_to_int()), read_var(String(sc["facing"]).hex_to_int())]
	var keep_line := arrival_keeps_line and entry == 1
	arrival_keeps_line = false
	if entry == 1 and not sc.is_empty() and not keep_line:
		step_drawn = {"at": [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15, read_byte(PARTY_DIR) & 3],
			"status": start_status.duplicate(), "draws": draws_seen}
	if entry != 1:
		arrival_step = false
	running_entry = entry
	step_fresh = step_next
	step_next = false
	draw_dirty = false
	dirty_from_damage = false
	dirty_kept = false
	if refresh_carry and EclScript.rule("refresh_flags_carry"):
		draw_dirty = true
		dirty_kept = true
	ecl_gfx = false
	damage_seen = false
	place_hold = false
	picture_up = false
	row24_left = WALK_MENU_LEFT if walk_menu_next else ""
	walk_menu_next = false
	list_lit = selected
	if after_lit >= 0 and EclScript.rule("exit_keeps_list"):
		list_lit = after_lit    # the list as the last script left it (main chat 222)
	after_lit = -1
	_runes_to_box = false
	pc = entry_offset(entry)
	stack.clear()
	if pc < 0:
		state = State.DONE
		return state
	state = State.RUNNING
	return run()


## Continues after a menu: writes the chosen index (0-based) and resumes.
## PRINT_RUNES (main chat 109, DOSBox): the original prints a rune string where the text cursor is, at once (not
## typed), each code c as glyph c + 1 of the game's font (8X8D1 block 201), white: 5:4's gnoll's paper puts the six
## dwarvish runes on the text box's row 18 under "YOU LOOK AT THE WRITING...", the 3D view untouched. Ours keeps them
## in the text as RUNE_BASE + c (drawn by main.gd). After a CLEAR_BOX (the view window cleared, no inner frame) they go
## into the view window instead, from row 5, two rows a PRINT_RETURN (4:21's elf scroll: three lines at screen y 40,
## 56, 72): rune_lines, shown while runes_shown. That page stays up after LOAD_AREA_MAP's mode 2 until the script's
## next stop is answered (the press after "...THE LAST PART IS EATEN AWAY."), then the view is empty (its inner frame,
## black) until the party turns or steps (view_blank). Ours had drawn the page in the 3D view's square a glyph off
## and dropped it at the mode 2, before the press: none of Pool's four rune texts was ever seen.
const RUNE_BASE := 0xE000
var rune_lines: Array[String] = []
var runes_shown := false
var runes_closing := false
var _keep_runes := false     # resume() from a typing wait: run() leaves the rune page up
## The place line CALL 0x2C90 drew: {"hide": 0x49FB then, "at": [x, y, facing]} (main's _place_line keeps it until the
## party is elsewhere); {} for the live cell.
var place_drawn := {}
## Pools (rule init_marks_redraw; Combat 266, *seen*: pdlab c266as3-as5 from the palace's TORCH won save, ECL1.73 at
## 9,12, LOOK, the objects of power's EXIT, 0x8050 CLEAR_TEXT_EXIT: the line drawn anew as "S 07:03 SEARCH", the clock
## after the ten minutes and the travel flag still 1; a second LOOK's exit keeps "S 07:03" while the clock reads 07:13;
## Talonius' Pools eclmenu.pas EclInit and UpdateEclDisplay, read only): loading an area's script marks the display
## (eclPicState.width), so the first exit or refresh after it draws the view and the place line again, then clears it.
var init_mark := false
## Main chat 206 (DOSBox, Curse 4.34: after the elf's pouch, 0x889C clears 0x4BFB, then PICTURE 255 and CALL 0x2E10: the
## line stays "W 17:31", "13,1 S" only at the next turn; Talonius' Curse eclvm.pas EclCall, read only): the refresh CALL
## redraws only with a redraw pending (a picture, a figure, the party moved or turned, the sky or colours, a DAMAGE
## page: draw_dirty), and a script's write to 0x49FB redraws nothing. place_hold: the line drawn before such a write
## is held in place_drawn, and a CALL with nothing pending keeps it.
var draw_dirty := false
## Curse (rule damage_sets_no_redraw): draw_dirty was set only by a DAMAGE page, which sets none of the refresh's
## flags in the original; the refresh then keeps a blanked place line blank (main chat 219, check 854).
var dirty_from_damage := false
## Curse (rule picture_off_clears_redraw; main chat 225, check 895, DOSBox: the Cave's gas spore, 4.34 ABEE: DAMAGE, then
## PICTURE 255 and CALL 0x2E10: the place line stays blank; Talonius' Curse EclPicture, read only): PICTURE 255 after a
## picture or a figure redraws the view itself and clears those two flags, so the refresh after it redraws only for what
## is left: a move or turn, the sky or colours, a load (dirty_kept), or a DAMAGE page's own mark (damage_seen: the line
## it blanked stays blank). ecl_gfx: a PICTURE or a figure since the last redraw (the original's eclGraphics,
## spriteShown); a treasure's or fight's COMBAT sets neither (check 741, DOSBox: after the pouch's treasure the line
## shows "13,1 W 17:27").
var dirty_kept := false
## Silver Blades (rule refresh_flags_carry; main chat 301, DOSBox twice: Mines level 9's canary, ECL2.51 0x96D2, STAY:
## the tainted air's DAMAGE, then 0x97F2's PICTURE 255 and CALL 0x2DCB; the first event after the level's arrival keeps
## the place line "51,50 E" at EXIT, the same event again blanks it; Talonius' Silver Blades eclvm.pas EclCall,
## NewEclDone, EclInit and eclmenu WriteGbvm, read only): the refresh's flags for a move or turn, the sky or colours and
## a load or arrival live across scripts (a plain step clears none of them) until a refresh CALL redraws. Set by
## begin_arrival and a script's write of those cells; each script starts with them pending (draw_dirty, dirty_kept).
var refresh_carry := false
var ecl_gfx := false
var damage_seen := false
var place_hold := false
## Main chat 206 (DOSBox, Curse's travel script 1.80 at Dagger Falls: CLEAR_BOX, NEW_ECL 37; 4.37's init loads its map
## and pieces and asks SHOP EXPLORE under "7,15 E 09:27"): Curse's arrival redraw after both loads wants a member list
## pick up (Talonius' Curse eclvm.pas EclLoadFiles, charSelectActive, read only), which CLEAR_BOX clears, so the line
## CLEAR_BOX drew stays into the new block. box_line: that line's text; box_line_kept: it, when NEW_ECL came next.
var box_line := ""
var box_line_kept := ""
## Main chat 281: the place line's square and facing as the game shows them (main.gd's, set at its start; "" where the
## line is the party's own square, Pool's and Curse's), for CLEAR_BOX's line in a game with status cells (Silver Blades).
var place_text := Callable()
## Chat 121 (GAME.OVR 0x403E, 0x19BA): entering an area, the original redraws the whole screen, place line and all
## (START.EXE 0x34AB), as soon as the init has run both a LOAD_AREA_MAP and a LOAD_AREA_DECO (flags DS:0x4433/0x4434
## under 0x4432), else after the init. begin_arrival() before the init; arrival_hide is 0x49FB at that redraw
## (-1: after the init), arrival_at the party's square then. 8:13's init loads both before it sets 0x49FB.
var arrival_hide := -1
## Chat 121 (GAME.OVR 0x82B0): a script's write to 0xC059 / 0xC05F sets the 3D backdrop's ground / horizon codes
## (DS:0x6F68 / 0x6F69; 0x2DD5A turns them into colours); every area entry resets them to 0x41 / 9 (0x7689 from
## 0x40A3: a white top line, grey lines, brown ground). 4:10's init writes 8 and 11, 8:29's 65 or 8.
const BACKDROP_GROUND := 0xC059
const BACKDROP_LINE := 0xC05F
var backdrop_ground := 0x41
var backdrop_line := 9
var arrival_at := []
## redraw_calls at that redraw: a refresh CALL after it (Curse's 3.21 init: CALL 0x2E10 after it sets 0x49FB) draws the
## place line again as 0x49FB then stands (main chat 204, DOSBox: SEARCH AREA at Voonlar's edge shows "E 09:27").
var arrival_calls := 0
## Chat 122: the highlight every horizontal menu shares (GAME.OVR's menu routine 0x2CC8C keeps it in DS:0x6B2B, one
## byte for the whole session, not saved). 0-based here. A menu lights it, made 0 for good when past its last word
## (0x2CCDE); a choice by letter leaves it on that word (0x2CF4B); ',' and '.' move it left and right, wrapping
## (0x2CE93, 0x2CEB7); Enter, Space and Escape leave it. A list (0x2D669: the script's vertical menu, WHO, shops'
## lists) makes it 0 as it opens (0x2D6B9); the YES / NO question 0x2D9A0 makes it 1 (NO). DOSBox: the walking
## menu lights it (after VIEW's EXIT, ENCAMP; after SEARCH, SEARCH); Enter and Space there do nothing.
static var menu_hl := 0
## CAST SPELL ON WHOM's member, one for the session (the original's castTarget / lastSpellTarget): the camp's or the
## adventure menu's CAST and VIEW's scroll or item pick share it. Entering CAST and leaving camp clear it; VIEW's entry
## doesn't (main chat 347, DOSBox, the Player's Curse p117a2: ALWYN's camp CURE SERIOUS WOUNDS on NESSA, then on
## TOMAS, MAGIC's EXIT, VIEW FAELAR, his REMOVE CURSE scroll: NESSA, then TOMAS lit, frames w347/a08, b05; Talonius'
## Curse camp.pas / magic.pas and Pool's castTarget, read only: alike).
static var cast_target: PartyMember = null


## The lit word of a horizontal menu of `count` words (as 0x2CCDE: past the end it is the first word from now on).
static func menu_lit(count: int) -> int:
	if menu_hl >= count or menu_hl < 0:
		menu_hl = 0
	return menu_hl


## Curse puts the shared highlight back on a menu's first word as some screens open (Talonius' Curse explore.pas and
## camp.pas set menuChoice to 1 before CAST, VIEW and ENCAMP from the walking menu, the camp's VIEW, MAGIC, REST and
## ALTER, MAGIC's CAST and MEMORIZE; read only. DOSBox, main chat 185, Tilverton: ENCAMP after ENCAMP's light opens on
## SAVE, MAGIC on CAST; ours kept the light's place, as Pool). game.json menus.first_word_on_open; Pool keeps it.
## Curse's picture-tint request (game.json "anim_request": the engine's cell, Curse's script cell 0x4AFF, the game's
## 0x4CFF): a script sets it before a PICTURE; while a horizontal menu waits the picture is tinted a pass at a time, and
## the menu clears it as it returns (Talonius' Curse menucore.pas MenuHorizontal, portrait.pas DisplayImageBuf, read
## only; DOSBox, main chat 195: the Wizard's Tower's bonds fade, ECL5.51 9D15). -1: none (Pool).
static var _anim_cell := -2


static func anim_request_cell() -> int:
	if _anim_cell == -2:
		var c := String(GameData.game().get("anim_request", ""))
		_anim_cell = c.hex_to_int() if c.begins_with("0x") else -1
	return _anim_cell


## first_word_on_open is true (Curse: every site) or the list of the sites that do it (Silver Blades: Talonius' Silver
## Blades explore.pas C, V, E and camp.pas M, R, A, CAST and MEMORIZE set the light to 1, the camp's V, the items list
## (viewchar.pas UseItemMenu keeps it) and the hall's vertical menu don't; read only; DOSBox, Combat 179: ENCAMP opens on
## SAVE, the walking VIEW on ITEMS, the camp's VIEW keeps the light). Sites: walk_view, walk_cast, hall (main.gd);
## encamp, camp_view, camp_magic, camp_rest, camp_alter, magic_cast, magic_memorize, items (the screens). An unnamed
## call ("") counts only where the switch is true.
static func menu_first(site: String = "") -> void:
	var on = GameData.game().get("menus", {}).get("first_word_on_open", false)
	if (on is bool and on) or (on is Array and site != "" and site in on):
		menu_hl = 0


## ',' (step -1) and '.' (+1) on a horizontal menu of `count` words (0x2CE93 / 0x2CEB7): the next word, wrapping.
static func menu_step(count: int, step: int) -> void:
	if count > 0:
		menu_hl = posmod(menu_lit(count) + step, count)
var _arrival_loads := -1
var redraw_pending := false   # a CALL 0x2C90 waits for its text to type: main keeps the old square till then
var redraw_calls := 0      # the CALLs that redrew the view so far (main's _arrival_held; main chat 194)
var view_redrawn := false   # the script ran something that redraws the view (main's _stale_view; main chat 110)
var view_blank := false
var _box_blank := false   # view_blank set by Curse's CLEAR_BOX (cleared by a view op or the script's stop)
var _box_blank_kept := false   # Pools' CLEAR_BOX: the black view outlasts the script (game.json clear_box_blanks_view)
var box_ends_big := false   # Curse's CLEAR_BOX drew the frame over a full-screen picture (main.gd drops it; main chat 281)
var _runes_to_box := false


## INPUT_STRING / INPUT_NUMBER: the script waits for typed text (passwords, "TYPE A SINGLE
## WORD", wagers). input_max is the most characters (digits) the original takes.
var input_max := 0
var input_numeric := false
var _input_dest := {}


func answer_input(text: String) -> State:
	if state != State.INPUT:
		return state
	moves += 1
	# Chat 123 (DOSBox, 7:23's password): the original keeps spaces typed before or after the answer (" NOKNOK" and
	# "NOKNOK " are wrong: the monster); ours stripped them and let the party through.
	text = text.to_upper().left(input_max)
	if input_numeric:
		# Chat 122 (DOSBox, 2:20's patrol, PAY: TYPE IN THE NUMBER OF GP YOU OFFER.): an empty answer, one with a letter
		# or a number over 65536 is asked for again (the field empty, the text kept); 65536 is taken as 0 (a word).
		# Ours took any of them as 0 (the cheapskates' fight). Chat 123 (DOSBox, the same PAY): the answer is read as
		# Turbo Pascal's Val reads a number: leading spaces skipped, a sign, '$' for hex (" 5", "+5", "05", "$A",
		# "$10000" = 65536 = 0, "-0" taken; "5 ", "-5", "5-3", "1 2", " " asked again). Ours stripped both ends.
		var v := val_number(text)
		if v < 0 or v > 65536:
			return state
		_write(_input_dest, v & 0xFFFF)
	else:
		# Combat 247 (*seen*: Pools' finale, ECL1.75 0x8F80 INPUT_STRING then COMPARE [033F], "": Enter on nothing gave
		# 'WRONG! BUT MY BLACK HEART LEAPS...', not YOU SAY NOTHING, lab combat247 o_fn1w4 k04-k05; Talonius' Pool v1.3,
		# Curse, Silver and Pools eclvm.pas EclInputString, read only): an empty answer is stored as one space.
		_write_string(_input_dest, text if text != "" else " ")
	state = State.RUNNING
	return run()


## A typed number as Turbo Pascal's Val reads it (chat 123): spaces before it, then '+' or '-', then decimal digits
## or '$' and hex digits, nothing after; -1 when it doesn't read (or is below 0).
static func val_number(text: String) -> int:
	var i := 0
	while i < text.length() and text[i] == " ":
		i += 1
	var neg := false
	if i < text.length() and text[i] in ["+", "-"]:
		neg = text[i] == "-"
		i += 1
	var base := 10
	if i < text.length() and text[i] == "$":
		base = 16
		i += 1
	var digits := "0123456789ABCDEF".left(base)
	if i >= text.length():
		return -1
	var v := 0
	while i < text.length():
		var d := digits.find(text[i].to_upper())
		if d < 0:
			return -1
		v = v * base + d
		i += 1
	if neg:
		v = -v
	return v if v >= 0 else -1


func choose(index: int) -> State:
	if state != State.MENU:
		return state
	moves += 1
	if not menu_vertical and anim_request_cell() >= 0:
		write_var(anim_request_cell(), 0)
	if coverage != null and _menu_kind != "who" and menu.size() > 1:
		var c := index
		if _menu_kind == "encounter" and index == 3 and not advance_offered():
			c = 4      # PARLAY sits where ADVANCE would be
		coverage.branch(block_key, _menu_at, "c%d" % c)
	if _menu_kind == "encounter":
		var enc_words := menu.duplicate()
		menu = []
		_menu_kind = ""
		if not _encounter_choice(index):
			return state      # the menu is shown again (both sides wait, or they close in)
		if _carry_chars > 0:
			# P211 (main chat 263, DOSBox at 6.64's Red Plume; Talonius' Curse EclEncounterMenu clears the bottom line
			# after its loop): the menu stays on row 24, its choice lit, while THE MONSTERS FLEE. types (see resume).
			row24_left = ENC_MENU_LEFT
			row24_words = enc_words
			row24_lit = index
		state = State.RUNNING
		return run()
	if _menu_kind == "press":
		if not _press_queue.is_empty():
			var page: Array = _press_queue.pop_front()
			_show_page(page)
			menu = [page[1]]
			return state
		if not _print_rest.is_empty():
			# A PRINT's page (_print_page): the box cleared, the rest of the text from its top row, the script on.
			text = _print_rest[0]
			_seams = _print_rest[1]
			_seams_text = text
			if _print_rest.size() > 2:
				_set_runs(text, _print_rest[2])
			_print_rest = []
			print_chars = typed_chars(text)
			text_changed = true
			_menu_kind = ""
			menu = []
			state = State.RUNNING
			_print_page("")      # a string longer than two boxes pages again
			if state == State.MENU:
				return state
			return run()
		damage_page = false
		press_plain = false
		if killed_page:
			killed_page = false
			_menu_kind = ""
			menu = []
			program = 3
			state = State.PROGRAM
			return state
		row24_left = PRESS_TO_CONTINUE
		_menu_kind = ""
		menu = []
		state = State.RUNNING
		return run()
	if _menu_kind == "yes_no":
		# Death Knights' YES_NO (Combat Chat 210; Pools' table 0x22): YES the equal flag, NO the not-equal flag, the
		# bottom line cleared (Talonius' Pools eclvm.pas EclYesNo, read only).
		compare = 0 if index == 0 else 1
		compare_eq_only = true
		_menu_kind = ""
		menu = []
		state = State.RUNNING
		return run()
	if _menu_kind == "who":
		selected = index
		list_lit = index      # chat 128: WHO's list lit the pick
		_menu_kind = ""
		menu = []
		state = State.RUNNING
		return run()
	if _menu_kind == "parlay":
		_write(_menu_dest, int(_parlay_values[index]) if index < _parlay_values.size() else 0)
		_menu_kind = ""
		menu = []
		state = State.RUNNING
		return run()
	# Main chat 166: a menu of one choice stores it too (0), as the original's HMENU and VMENU (Talonius' Pool v1.3
	# EclHMenu, EclVMenu: WriteGbvm whatever the count); the bank sweep's check 23: 5:4's PRESS BUTTON menu into
	# 0x6E81 left 0 in the original, the start's 13 in ours.
	_write(_menu_dest, index)
	menu = []
	state = State.RUNNING
	return run()


## Continues after the temple closes.
func close_temple() -> State:
	if state != State.TEMPLE:
		return state
	write_byte(TEMPLE_FLAG, 0)
	state = State.RUNNING
	return run()


## Continues after the screen PROGRAM opened. PROGRAM 9 (camp) ends the script, as in the
## original; the others carry on with the next instruction.
func close_program() -> State:
	if state != State.PROGRAM:
		return state
	var was := program
	program = -1
	# A number the game doesn't run (game.json program_arms: Silver Blades' 3, main chat 252) goes on with the script.
	var arms = GameData.game().get("program_arms", null)
	if (was == 9 or was == 3) and not (arms is Array and not float(was) in arms):
		state = State.DONE
		return state
	state = State.RUNNING
	return run()


## Continues after the vault closes (Silver Blades).
func close_vault() -> State:
	if state != State.VAULT:
		return state
	state = State.RUNNING
	return run()


## Continues after the shop closes.
func close_shop() -> State:
	if state != State.SHOP:
		return state
	if not _shop_from_table:
		write_byte(SHOP_FLAG, 0)
	_shop_from_table = false
	# P72 (combat lane, Combat Chat 15): the shop's TREASURE list ends with the shop, as a fight's
	# does at end_combat(); kept, a later fight whose event sets no TREASURE (the Slums orcs) took
	# the shop's whole stock as its pile.
	treasure = []
	treasure_items = []
	state = State.RUNNING
	return run()


## Every COMBAT ends by zeroing the script's fight modifiers 0x6E70-0x6E72 (to-hit and
## movement, used by the combat screen; GAME.OVR 0x6BAF, side lane 2026-11-14), and the two
## fight switches 0x6DE3 (no monster's item on the pile, read at 0x567D) and 0x6DE6 (the party
## can't be destroyed, read at 0x5B0F): 0x6BDB / 0x6BE6. Chat 63: New Phlan's tavern brawl (3:0
## 0xA767) sets both; ours kept 0x6DE3 = 1 after it, so no later fight dropped a monster's item.
func _clear_fight_mods() -> void:
	for a in [0x6E70, 0x6E71, 0x6E72, 0x6DE3, 0x6DE6]:
		write_byte(a, 0)


## Continues after a fight. `result`: 0 = the party won (the script reads it).
func end_combat(result: int) -> State:
	if state != State.COMBAT:
		return state
	write_byte(COMBAT_RESULT, result)
	_clear_fight_mods()
	_post_combat_rules(result)
	monsters = []
	monster_teams = []
	monster_morale = []
	treasure = []
	treasure_items = []
	PartyMember.colours_drawn.clear()
	state = State.RUNNING
	return run()


## Pools' end of a COMBAT (ecl.json rules post_combat_compare and post_combat_clears_count; Combat 247, Talonius' Pools
## postcbt.pas PostCombat and charhlp.pas ClearEncounterState, read only): the comparison is EQ unless the party fled
## (or fell), NE then, the other four flags clear, so a script's IF_EQ after COMBAT asks "won?"; and the count of loaded
## monsters goes back to 0, so a script that loads and fights again gets its monsters. DOSBox (main 320's finale walk
## fn1, ECL1.75 0x8850 COMPARE [025C], 2 with [025C] 1: THE BRAVE ACT IS SOMEWHAT SUCCESSFUL, NE; the fight won, the
## original's IF_EQ at 0x8A44 went on to THE DUEL BETWEEN GOTHMENES AND ELMINSTER; lab combat247 o_fn1w2 k01-k02). Ours
## kept the countermand's NE: SUDDENLY YOU HEAR GOTHMENES COMMAND, 'RETURN!', and the fight again had no monsters
## (63 loaded since no CLEAR_MON), so the script looped (u_fn2).
func _post_combat_rules(result: int) -> void:
	if EclScript.rule("post_combat_compare"):
		compare = 1 if result & 1 else 0
		compare_eq_only = true
	if EclScript.rule("post_combat_clears_count"):
		monsters_loaded = 0


## Continues after a DELAY pause.
func resume() -> State:
	if state != State.WAIT:
		return state
	if _enc_waited:
		_enc_waited = false
		_show_encounter_menu()
		return state
	# A wait for the text to type (chat 117) isn't a stop the player answers: the rune page stays up through it
	# (P132, main chat 149, DOSBox: 4:21's elf scroll keeps its runes under "...THE LAST PART IS EATEN AWAY." and its
	# PRESS <ENTER>; since chat 117 the typing wait before that press cleared them, the view black or the picture).
	_keep_runes = typing_wait
	if typing_wait and row24_left == ENC_MENU_LEFT:
		row24_left = ""      # the encounter menu's line has typed: the original clears row 24 (P211)
	typing_wait = false
	menu_wait = false
	state = State.RUNNING
	return run()


## Typed characters a resumed script starts with (see run): an encounter menu's own line (P211, _encounter_choice).
var _carry_chars := 0


func run(max_steps: int = 20000) -> State:
	var steps := 0
	print_chars = _carry_chars
	_carry_chars = 0
	redraw_pending = false
	if runes_closing and not _keep_runes:
		runes_closing = false
		runes_shown = false
		rune_lines = []
		view_blank = true
	_keep_runes = false
	while state == State.RUNNING:
		steps += 1
		if steps > max_steps:
			_fail("step limit reached at %04X" % (pc + EclScript.BASE))
			break
		var ins := ecl._read(pc)
		if ins.is_empty():
			_fail("cannot decode instruction at %04X" % (pc + EclScript.BASE))
			break
		_at = pc
		if coverage != null:
			coverage.hit(block_key, pc, ecl.instructions.has(pc))
		var next := pc + int(ins["size"])
		pc = next
		_exec(ins)
	if state in [State.DONE, State.IDLE]:
		box_line_kept = ""    # read only at a NEW_ECL (main.gd); kept no further than the script that set it
	if _box_blank and not _box_blank_kept and state in [State.DONE, State.IDLE]:
		# Curse's CLEAR_BOX: the view comes back when the script stops (DOSBox, Yulash's SNEAK IN, main chat 192).
		_box_blank = false
		view_blank = false
	return state


## A full screen over the walking screen (VIEW, the camp) draws it anew on the way back: Pools' kept CLEAR_BOX black
## ends (Combat 277, o_trn2 k46). main.gd calls it.
func end_kept_blank() -> void:
	if _box_blank_kept:
		_box_blank_kept = false
		_box_blank = false
		view_blank = false


# ---------------------------------------------------------------- memory

## The character window's addresses: Pool's 0x300 from CHAR_WINDOW; Pools' window (rule window_raw) is its 510-byte record,
## 0x200, so the engine cells past it (0x6DD2 REST_PERIOD, 0x6DD3 REST_PERCENT...) stay cells (main chat 302).
static func _in_window(addr: int) -> bool:
	return addr >= CHAR_WINDOW and addr < CHAR_WINDOW + (0x200 if EclScript.rule("window_raw") else 0x300)


func read_byte(addr: int) -> int:
	addr &= 0xFFFF
	if addr == PARTY_SIZE and party != null:
		return party.size()
	if _in_window(addr):
		var v := _char_get(addr - CHAR_WINDOW)
		if v >= 0:
			return v & 0xFF
	return mem[addr]


func write_byte(addr: int, value: int) -> void:
	addr &= 0xFFFF
	if _in_window(addr) and _char_set(addr - CHAR_WINDOW, value & 0xFF):
		return
	_note_redraw(addr, value)
	mem[addr] = value & 0xFF
	if not hi.is_empty():
		hi.erase(addr)
	if addr == BACKDROP_GROUND:
		backdrop_ground = value & 0xFF
	elif addr == BACKDROP_LINE:
		backdrop_line = value & 0xFF


## The original keeps each ECL address of three windows as a 16-bit cell of its own: 0x4900-0x4CFF
## (the flags), 0x6B00-0x6EFF (the character window and the scratch bytes) and 0x9700-0x98FF.
## Its variable write (GAME.OVR 0x814A, the address classed at 0x7BCE) stores the whole value
## there, whatever the operand's type, and its read (0x82DF, from 0x7609 for types 1 and 3)
## gives the whole cell back. The script image (0x9900-0xB6FF) holds bytes. Chat 25 (lab, 7:26's
## tile loop: ADD into [4A09] as a word left 0x4A0A at 7 in ours, 0 in the original).
static func is_cell(addr: int) -> bool:
	return (addr >= 0x4900 and addr < 0x4D00) or (addr >= 0x6B00 and addr < 0x6F00) \
			or (addr >= 0x9700 and addr < 0x9900)


## A script's variable read: the whole cell in the windows (the character window's named fields
## as the original gives them, coins as words), else a byte.
func read_var(addr: int) -> int:
	addr &= 0xFFFF
	if addr == PARTY_SIZE and party != null:
		return party.size()
	if _in_window(addr):
		var v := _char_get(addr - CHAR_WINDOW, true)
		if v >= 0:
			return v & 0xFFFF
	if is_cell(addr):
		return mem[addr] | (int(hi.get(addr, 0)) << 8)
	return read_byte(addr)


## A script's variable write (GAME.OVR 0x814A): the whole value (16 bits) into a cell, a byte
## elsewhere.
## The interface state as Curse's WriteGbvm keeps it (main chat 191; Talonius' Curse eclmenu, read only): a script's
## write that changes the 3D-view cell makes the state before it `prev_ifc` and the new one 3 (the overland, for 0) or
## 4 (the 3D view); the engine's own write of 1 on a block load (EclInit) changes neither. A camp save on the overland
## keeps prev_ifc at 0x3206 (DOSBox, checks 704-705).
var ifc_state := 4
var prev_ifc := 4


## A script's write that the refresh CALL cares about (see draw_dirty, place_hold).
## Death Knights (rule exit_redraws_moved): a script wrote the party's square or facing since the view was last drawn
## (Pools' WriteGbvm sets the picture state dirty on cells 0x33, 0x34 and 0x10, so UpdateEclDisplay draws the view).
var pos_dirty := false


func _note_redraw(addr: int, value: int) -> void:
	if addr == 0x49FB:
		if state == State.RUNNING and running_entry != 4 and place_drawn.is_empty() and mem[addr] != value & 0xFF:
			place_drawn = {"hide": mem[addr], "at": [mem[PARTY_X] & 15, mem[PARTY_Y] & 15, mem[PARTY_DIR] & 3]}
			place_hold = true
	elif addr in [PARTY_X, PARTY_Y, PARTY_DIR, SKY_OUTDOORS, SKY_INDOORS, BACKDROP_GROUND, BACKDROP_LINE]:
		# Main chat 237 (DOSBox, check 1102: ECL2.1's thief, PICTURE 255 at 0xB09C, then C04B-C04D and THE MAN LEADS
		# YOU ...): a redraw before a script's move drew the old square, which stays on screen through the text; ours
		# took the move as drawn and showed the new square.
		if addr in [PARTY_X, PARTY_Y, PARTY_DIR] and state == State.RUNNING and mem[addr] != value & 0xFF:
			view_redrawn = false
			pos_dirty = true
		draw_dirty = true
		dirty_from_damage = false
		dirty_kept = true
		if state == State.RUNNING:
			refresh_carry = true   # a script's write, not the walk's (see refresh_carry)


## Pools (ecl.json rule loaded_map_cell; Combat 273, *seen*: DOSBox lab combat273 c273zal, c273zalq: Zhentil Keep's
## alarm, ECL1.19 0x8283 ADD 3, [00C6] and 0x82D6 LOAD_MON 79, [00C6]: from a load of the Player's p171a_zk_inside the
## original's [00C6] is 19 whatever the save's byte (5, then 7), so 22 ZHENTIL WARRIORs; ours read the save's 5: 8):
## each read of a 3D map, LOAD_FILES's and a saved game's load, writes the map's id into that cell, the area state's
## loadedMapId (Talonius' Pools view3d.pas Load3DMap, types.pas TAreaState, saveload.pas LoadGame, read only). ECL1.19's
## init writes 5 there after its LOAD_FILES, so the first entry keeps 5.
func mark_loaded_map(m: int) -> void:
	var c = EclScript.rule_value("loaded_map_cell")
	if c != null:
		write_byte(EclScript.to_engine(String(c).hex_to_int()), m)


func write_var(addr: int, value: int) -> void:
	addr &= 0xFFFF
	value &= 0xFFFF
	if addr == VIEW_3D and mem[addr] != (value & 0xFF):
		prev_ifc = ifc_state
		ifc_state = 3 if value == 0 else 4
	if _in_window(addr) and _char_set(addr - CHAR_WINDOW, value, true):
		return
	if not is_cell(addr):
		write_byte(addr, value)
		return
	_note_redraw(addr, value)
	mem[addr] = value & 0xFF
	if value >> 8:
		hi[addr] = value >> 8
	elif not hi.is_empty():
		hi.erase(addr)


# ---------------------------------------------------------------- character window

const _COIN_AT := {0xBB: 0, 0xBD: 2, 0xBF: 1, 0xC1: 3, 0xC3: 4}   # offset -> money index
## Silver Blades' (rule window_reads_silver; main chat 258, Talonius' Silver Blades eclmenu.pas SpecialReadZ1 and
## SpecialWriteZ1, read only): silver at 0xBD and electrum at 0xBF (no script uses either), and the gems at 0xC5, which
## the Well's toll reads and writes (ECL1.33 B462).
const _COIN_AT_SILVER := {0xBB: 0, 0xBD: 1, 0xBF: 2, 0xC1: 3, 0xC3: 4, 0xC5: 5}


## Silver Blades' status codes in the window (0x100) by ours' status.
const _SILVER_STATUS := {PartyMember.STATUS_OKAY: 1, SpecialAffects.GONE: 2, PartyMember.STATUS_DEAD: 3,
		PartyMember.STATUS_DYING: 4, PartyMember.STATUS_UNCONSCIOUS: 5, PartyMember.STATUS_RUNNING: 6, SpecialAffects.STONED: 7}


func _coins_at() -> Dictionary:
	return _COIN_AT_SILVER if EclScript.rule("window_reads_silver") else _COIN_AT


## The parley bonus for a charisma (window field 0x2CF); below 3 the original leaves it unset.
static func charisma_bonus(cha: int) -> int:
	if cha >= 18:
		return 60
	if cha >= 8 and cha <= 12:
		return 25
	return {3: 0, 4: 5, 5: 10, 6: 15, 7: 20, 13: 30, 14: 35, 15: 40, 16: 50, 17: 55}.get(cha, 0)


func selected_member() -> PartyMember:
	return party[selected] if selected >= 0 and selected < party.size() else null


## A field of the selected member, or -1 if `off` isn't one (then it's plain memory).
## Pools of Darkness' character window (rule window_raw; main chat 301; Talonius' Pools eclmenu.pas SpecialReadZ1 and
## SpecialWriteZ1, read only; docs/pools-changes.md 4.2b): window offset n is the current member's own record byte n,
## no computed fields; a byte at a time (the byte bank's widths: a word is two reads). Writes reach only some fields
## (_char_set_raw, main chat 302); the window keeps nothing itself. No Pools script runs in ours yet.
func _game_record(m: PartyMember) -> PackedByteArray:
	return RecordMap.from_engine(m.to_record(), m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())


func _char_get_raw(off: int) -> int:
	var m := selected_member()
	if m == null:
		return 0
	var g := _game_record(m)
	return g[off] if off >= 0 and off < g.size() else 0


func _char_set_raw(off: int, v: int) -> void:
	# Main chat 302 (docs/pools-changes.md 7.4; Talonius' Pools eclmenu.pas SpecialWriteZ1 and WriteGbvm, read only): the
	# write comes once with the operand's whole value (a word write is not two byte writes) and only these offsets take
	# it: the memorized spells (0x1E-0xAA, a byte each), age (0xB0, the word), base movement (0x137), a coin kind (any
	# offset in 0x14B-0x150 sets kind (off - 0x14B) / 2 to the whole value), alignment (0x167), base AC (0x170), magic
	# resistance (0x1EB), status (0x1ED, and in play = status is okay), side (0x1EF), current HP (0x1FC). Any other
	# offset (age's high byte too) is dropped.
	var m := selected_member()
	if m == null:
		return
	if off >= 0x1E and off <= 0xAA:
		var gs := _game_record(m)
		gs[off] = v & 0xFF
		m.memorized_from_game(gs)
		return
	if off >= 0x14B and off <= 0x150:
		var i := 4 + ((off - 0x14B) >> 1)     # platinum, gems, jewellery: the engine's coins 4-6 (record.json)
		m.money[i] = v & 0xFFFF
		return
	var b := v & 0xFF
	match off:
		0xB0:
			m.age = v & 0xFFFF
			m.raw.encode_u16(0x30, v & 0xFFFF)
		0x137:
			m.base_movement = b
			m.raw[0x72] = b
		0x167:
			m.raw[0xA0] = b
			m.alignment = PartyMember.ALIGNMENTS[b] if b < PartyMember.ALIGNMENTS.size() else "?"
		0x170:
			m.base_ac_60 = b
			m.raw[0xA9] = b
		0x1EB:
			var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
			if g.size() > off:
				g[off] = b
				m.set_meta(PartyMember.GAME_RECORD_META, g)
		0x1ED:
			m.status = b
			m.raw[0x10D] = 1 if b == PartyMember.STATUS_OKAY else 0
		0x1EF:
			m.raw[0x10E] = b
		0x1FC:
			m.hp = b


func _char_get(off: int, whole := false) -> int:
	if EclScript.rule("window_raw"):
		return _char_get_raw(off)
	if off == 0x2B1 or off == 0x2B4:
		return maxi(selected, 0)
	if selected < 0 and selected_creature >= 0 and off == 0x10C:
		return monster_teams[selected_creature]
	var m := selected_member()
	if off == 0x2CF:
		return charisma_bonus(m.stats[5] if m != null and m.stats.size() > 5 else 0)
	if off == 0x100:
		if _char_not_found:
			# Silver Blades (rule not_found_sticks; main chat 286; Talonius' Silver Blades SpecialReadZ1, read only): the
			# flag stays until a LOAD_CHAR finds a figure or a WHO, so every read gives 0; Curse's read clears it.
			if not EclScript.rule("not_found_sticks"):
				_char_not_found = false
			return 0
		if m == null:
			# Main chat 236 (check 1083, Curse's guildmaster raid, ECL2.2 0x9D77): a creature LOAD_CHAR selected past the
			# party is a loaded figure, enabled, so it reads 1 (both games' window read gives 1 for an enabled figure;
			# DOSBox: the original's loop makes four of the 15 thieves allies, its Fire Knives then pick among 10).
			# Ours read 0 there: the loop stopped at once and no thief fought for the party.
			return 1 if selected_creature >= 0 else 0
		if EclScript.rule("window_reads_silver"):
			# Silver Blades (main chat 258; Talonius' Silver Blades eclmenu.pas SpecialReadZ1, read only): the status as a
			# code, 1 okay, 2 gone, 3 dead, 4 dying, 5 unconscious, 6 fled, 7 stone (0 any other). ECL2.52 A41D's heal
			# (the dwarf by Tyr) takes every member whose code AND 127 isn't 0: ours' 0x80 left the fallen out.
			return int(_SILVER_STATUS.get(m.status, 0))
		return 1 if m.status == PartyMember.STATUS_OKAY else 0x80
	if m == null:
		return -1 if off >= 0x200 else 0
	var wg := EclScript.window_game(off)
	if wg >= 0:
		# Champions (main chat 269; ecl.json window_game): the member's own record byte, as loaded (ECL1.17 9C6D's tithe
		# on entering an outpost reads the knight's order 0x61, his level 0xCD and the gender 0xD6).
		var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		return g[wg] if wg < g.size() else 0
	if off < 0x10:
		if selected == _blank_name:
			return 0
		return m.name.unicode_at(off) if off < m.name.length() else 0
	if off >= 0xBB and off <= (0xC6 if EclScript.rule("window_reads_silver") else 0xC4):
		var base := off - ((off - 0xBB) & 1)
		var coins: int = m.money[_coins_at()[base]]
		# A script's read (whole) gets the coins as a word (GAME.OVR 0x7D26-0x7D8A); the byte
		# after each is a plain cell there. The engine's byte reads keep the two halves.
		if whole:
			return coins if off == base else -1
		return coins & 0xFF if off == base else (coins >> 8) & 0xFF
	if off >= 0xA5 and off <= 0xAC:
		return m.thief_skill(tables, off - 0xA5) if tables != null else 0
	if EclScript.rule("window_reads_silver"):
		# Silver Blades' window reads (main chat 258; Talonius' Silver Blades eclmenu.pas SpecialReadZ1, read only): its
		# scripts read Charisma (ECL2.49-51), the race in Silver Blades' own numbers (PARTY_CHECK 6B72: 2.49-51, 2.64,
		# 3.96), max HP and current HP (2.52 copies one into the other), the ranger level (3.80, 3.82); ours read plain
		# cells there. A class level adds the earlier one once active, as Curse's 0xC9.
		var lv := {0xC9: 5, 0xCA: 0, 0xCB: 6, 0xCC: 2, 0xCF: 3, 0xD0: 4}
		if lv.has(off):
			var c: int = lv[off]
			return m.level_in(c) + SilverRules.old_level(m, c) * SilverRules.earlier(m, 7)
		match off:
			0x19: return m.stats[5] if m.stats.size() > 5 else 0
			0x72:
				var g := SilverRules._g(m)
				var at := SilverRules._hex("race_at", -1)
				return g[at] if at >= 0 and at < g.size() else 0
			0x76: return m.hp_max
			0xA0: return m.raw[0x73] if m.raw.size() > 0x73 else 0
			0x119: return m.hp
	if off == 0x72 and EclScript.rule("window_reads_race"):
		return m.race_id      # Curse (rule window_reads_race; Pool's window has no case for it, below)
	if EclScript.rule("window_reads_curse"):
		# Curse's window reads (rule window_reads_curse; Talonius' Curse SpecialReadZ1, read only; main chat 220):
		# 0x15 Intelligence, 0xC9 the magic-user level (an active earlier class's added), 0xD6 the gender (1 female):
		# 5.50's Silk marks only a woman (check 869, DOSBox: ALWYN). Pool's window has no case for them (plain cells).
		match off:
			0x15: return m.stats[1]
			0xC9: return m.level_in(5) + CurseTraining.old_level(m, 5) * CurseTraining.earlier(m)
			0xD6: return m.raw[0x9E] if m.raw.size() > 0x9E else 0
			0xE4:
				# Main chat 231 (SpecialReadZ1: scriptFlags[0] and 1, the byte a flagged Hillsfar import sets,
				# saveload.pas): 1.80's journeys pin a note to the first such member's chest (B2EB). Ours read a
				# plain cell (0): no note ever.
				var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
				var at := String(GameData.game().get("hillsfar", {}).get("script_flags_at", "0x192")).hex_to_int()
				return g[at] & 1 if g.size() > at else 0
	match off:
		0x18: return m.stats[4]
		# Not 0x72 (race): the original's window read (GAME.OVR 0x7C8F) has no case for it, so
		# [6B72] is a plain cell no script writes, 0 (chat 48, DOSBox at 8:29 5,8: cell 0 and 980D 0
		# after the search loop). The secret-door searches' elf / half-elf bonus (1:24, 5:7, 7:22,
		# 7:23, 8:13, 8:29's table at 0xAFE5) never applies there, and 1:18 counts everyone non-human.
		0x73: return m.class_id
		0x9B: return m.saves[1] if m.saves.size() > 1 else 20
		0xB8: return m.npc
		0xD8: return m.raw[0xA0] if m.raw.size() > 0xA0 else 0
		0x10C: return m.script_team
		0x11B: return m.cached_move()     # record +0x11C, the cached movement (main chat 164)
	return -1


func _char_set(off: int, v: int, whole := false) -> bool:
	if EclScript.rule("window_raw"):
		_char_set_raw(off, v)
		return true
	if selected < 0 and selected_creature >= 0 and off == 0x10C:
		monster_teams[selected_creature] = v
		return true
	if selected < 0 and selected_creature >= 0 and off == 0xB8:
		monster_morale[selected_creature] = (v - 0x32 if v > 0xB2 else v) & 0xFF
		return true
	var m := selected_member()
	if m == null:
		return false
	if off == 0:
		if v == 0:
			_blank_name = selected
		return true
	if off >= 0x1B and off <= 0x64 and EclScript.rule("window_wiz"):
		# Death Knights (Combat 212; GAME.OVR 0x766B-0x769A): the member's spell block, slot off - 0x1B (ECL1.36 spends
		# a cast by writing its id + 128 there: learning again).
		var b := m.memorized_game_bytes()
		var slot := off - 0x1B
		while b.size() <= slot:
			b.append(0)
		b[slot] = v
		var out: Array[int] = []
		for k in range(b.size() - 1, -1, -1):
			var w := int(b[k])
			if w != 0:
				out.append((w & 0x7F) + PartyMember.LEARNING if w & 0x80 else w)
		m.memorized = out
		return true
	if off == 0x100 and EclScript.rule("window_reads_silver"):
		# Silver Blades' SpecialWriteZ1 (main chat 258, read only): 1 makes the member okay and in play (ECL2.52's heal
		# revives the fallen); any other value does nothing (no dismissal, no stone).
		if v == 1:
			m.status = PartyMember.STATUS_OKAY
		return true
	if off == 0x100:
		# GAME.OVR 0x803F: 0 dismisses; 0x87 turns the member to stone (the trap door in
		# Valjevo's castle, "TURNS TO STONE"); other values of 0x80+ only mark it unable.
		if v == 0:
			_dismiss = true
		elif v == 0x87:
			m.status = SpecialAffects.STONED
		return true
	if off == 0x119 and EclScript.rule("window_reads_silver"):
		m.hp = v      # Silver Blades' SpecialWriteZ1: the current hit points (ECL2.52 writes max HP there)
		return true
	if off >= 0xBB and off <= (0xC6 if EclScript.rule("window_reads_silver") else 0xC4):
		var base := off - ((off - 0xBB) & 1)
		var i: int = _coins_at()[base]
		if whole:
			# A script's write stores the word (GAME.OVR 0x7FB3-0x8017); the byte after is a cell.
			if off != base:
				return false
			m.money[i] = v
			return true
		if off == base:
			m.money[i] = (m.money[i] & 0xFF00) | v
		else:
			m.money[i] = (m.money[i] & 0xFF) | (v << 8)
		return true
	if off >= 0x1B and off <= 0x70 and EclScript.rule("spell_slots_memorized"):
		# Silver Blades (main chat 277, DOSBox: the flame sphere's DISPEL spends SOOTHY Q's slots 65 and 66 through
		# [6B1B + slot]; Talonius' Silver Blades SpecialWriteZ1, read only): the window's 0x1B..0x65 is memorized
		# slot offset - 0x1B (from 0); 0x66..0x70 nothing; the cell keeps the value too.
		var pfs := RecordMap.packed_field()
		if not pfs.is_empty() and off - 0x1B < int(pfs[1]):
			var gs := RecordMap.from_engine(m.to_record(), m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())
			if int(pfs[0]) + off - 0x1B < gs.size():
				gs[int(pfs[0]) + off - 0x1B] = v & 0xFF
				m.memorized_from_game(gs)
		return false
	if off >= 0x20 and off <= 0x70 and EclScript.rule("window_spell_slots"):
		# Curse (main chat 240, check 1182, DOSBox: the Shrine's altar door, 4.33 A75C: SPELL finds TOMAS's FIND TRAPS
		# in slot n, the script writes 0 at [6B20 + n] and his next HOLD PERSON is gone; Talonius' Curse SpecialWriteZ1,
		# read only): the window's 0x20..0x70 is memorized slot offset - 0x1F (the game record's 84 slots), and the
		# cell keeps the value too. Ours took Pool's layout (record byte offset - 8): nobody's spell went.
		var g := RecordMap.from_engine(m.to_record(), m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())
		var pf := RecordMap.packed_field()
		if not pf.is_empty() and off - 0x1F < int(pf[1]) and int(pf[0]) + off - 0x1F < g.size():
			g[int(pf[0]) + off - 0x1F] = v & 0xFF
			m.memorized_from_game(g)
		return false
	if off >= 0x20 and off <= 0x70:
		# Chat 62, GAME.OVR 0x7F6C: the record's bytes 0x18..0x68 as they lie (offset - 8: the memorized
		# spells, the spell book...), and the cell as well (0x8199 stores it first); a read is the plain
		# cell (0x7C9F has no case for them). Ours had 0x21.. as the memorized list from its top.
		m.set_record_byte(off - 8, v & 0xFF)
		return false
	match off:
		0xB8:
			m.npc = v
			# The same byte of the record (the original's saves carry it; chat 31).
			if m.raw.size() > 0xB8:
				m.raw[0xB8] = v
			# The original's write goes to the record's +0x84, the morale (GAME.OVR 0x7F94: less 0x32 over
			# 0xB2; Combat Chat 32), which its fights' morale check reads.
			m.morale = (v - 0x32 if v > 0xB2 else v) & 0xFF
			if m.raw.size() > 0x84:
				m.raw[0x84] = m.morale
			return true
		0x10C:
			m.script_team = v
			# The original keeps it in the record (GAME.OVR 0x8074-0x80C5): 0x10E the side, 0x10F
			# computer-run; so a save carries it (combat lane, Combat Chat 6).
			if m.raw.size() > 0x10F and v in [0, 0x80, 0x81]:
				m.raw[0x10E] = 1 if v == 0x81 else 0
				m.raw[0x10F] = 0 if v == 0 else 1
			return true
		0xD8:
			if m.raw.size() > 0xA0:
				m.raw[0xA0] = v
			return true
	return false


## The player's own selection and the script's (Combat Chat 18, GAME.OVR; seen in DOSBox: the inn's WHO WILL
## PAY? answered with the sixth member, its script's LOAD_CHAR, then the camp opens with the first member lit,
## the one selected on the walking screen). The main loop keeps the selected member each time the walking
## menu returns (0x40E3 -> 0x4436); every LOAD_CHAR flags the selection as the script's (0x102C: 0x4430 = 1);
## EXIT (0xDAC) and PROGRAM (0x3B5C) put the kept member back when the flag is set and clear it. WHO's pick
## sets no flag: it stays unless a LOAD_CHAR follows. Not modelled: LOAD_CHAR with the high bit clears the flag
## when it lands on the kept member while the party's redraw flags (0x84D2, 0x84D3) are set (0x10AE).
var walk_selected := -1
var _script_pick := false


func _restore_pick() -> void:
	if not _script_pick:
		return
	_script_pick = false
	if party != null and walk_selected >= 0 and walk_selected < party.size():
		selected = walk_selected
		selected_creature = -1


## Chat 118 (START.EXE 0x77A4: the printer steps over spaces without 0x7737's per-character wait; DOSBox at speed 4:
## THE SHOP SPECIALIZES IN ARMS AND ARMOR. 'CAN I SHOW YOU OUR WARES?' types its 56 other characters in 2.33 s):
## a text's typing time counts its characters other than spaces.
static func typed_chars(s: String) -> int:
	return s.length() - s.count(" ")


## LOAD_CHAR n: selects party member n & 0x7F. With the high bit the original redraws the
## party, and a member dismissed through the window (0x6C00 = 0) leaves now.
## Chat 113: the original types a script's text before the next instruction runs (START.EXE 0x7782), so an
## instruction that changes the screen after it (a figure walking up, a picture, a member joining or leaving) waits
## for the text printed since the script last stopped (DOSBox: 1:18's tavern, YOU HAVE ENTERED A CROWDED TAVERN.
## types over the old view, then the drunk's picture, then the next text). True: wait that typing time, then the
## instruction runs again (print_chars is spent, so it runs on).
func _wait_typing(for_menu := false) -> bool:
	if print_chars <= 0 or running_entry == 2 or text.strip_edges() == "":
		return false
	menu_wait = for_menu
	pc = _at
	delay_chars = print_chars
	print_chars = 0
	typing_wait = true
	state = State.WAIT
	return true


## Main chat 220: the text before a Curse WHO and the WHO's own prompt (see WHO, rule who_keeps_cursor).
var _who_prev := ""
var _who_text := ""


## Curse's one-shot "not found" from a LOAD_CHAR past the list's end (rule load_char_not_found; never set for Pool).
var _char_not_found := false


func _load_char(v: int) -> void:
	_script_pick = true
	if _blank_name >= 0 and _blank_name < party.size():
		(party[_blank_name] as PartyMember).name = ""
	_blank_name = -1
	var dismissed := false
	if v & 0x80 and _dismiss and selected_member() != null:
		party.remove_at(selected)
		party_changed = true
		dismissed = true
	_dismiss = false
	var i := v & 0x7F
	var k := i - party.size()
	# Chat 21, from GAME.OVR 0x1026: LOAD_CHAR walks n figures down the list from its head and points the
	# window at the one it reaches; past the end of the list it leaves the window where it was (the member
	# selected before stays). Ours had "no one" (-1), so the parley bonus (0x6DCF) read 0 ever after:
	# 2:20's patrols were angered at every parley.
	_char_not_found = false
	if i < party.size():
		selected = i
		selected_creature = -1
	elif k < monster_teams.size():
		selected = -1
		selected_creature = k
	elif EclScript.rule("load_char_not_found"):
		# Curse: past the list's end the window stays where it was too, but the next read of the condition cell
		# (0x100) gives 0 once (Talonius' Curse EclLoadCharacter, SpecialReadZ1, read only): ECL2 block 2's
		# guildmaster fight walks LOAD_CHAR up the figures until it reads 0.
		_char_not_found = true
	if v & 0x80 and (dismissed or not EclScript.rule("load_char_lights_on_dismiss")):
		# Curse (rule load_char_lights_on_dismiss; main chat 240, check 1182, DOSBox: the Shrine's altar door, 4.33 A786
		# LOAD_CHAR [6E7A] + 128 after TOMAS DETECTS A TRAP: GARRET stays lit; Talonius' Curse EclLoadCharacter, read
		# only): the high bit redraws the list only when it dismisses the member. Pool's (chat 114) lights the member.
		list_lit = selected


## The text box as the original's printer fills it during a DAMAGE (chat 43, DOSBox at 5:6's
## altar): rows 17-22 (0..5 here), 38 columns. Each hit line starts on a new row (GAME.OVR 0x9691
## sets the column to 38 first); a line that fills the row leaves the cursor on the next one; a
## new row past the box shows "PRESS ANY KEY TO CONTINUE" (the printer) and starts a clear box,
## and a cursor already past it before a line gives "PRESS <ENTER>/<RETURN> TO CONTINUE" (0x9661).
## Pages waiting for their key: [text, row 24's prompt] each; the last one is the box itself.
const PRESS_ANY_KEY := "PRESS ANY KEY TO CONTINUE"
var _box_rows := PackedStringArray()
var _box_row := 0
var _box_pages: Array = []
## Pools (main chat 337, *seen*: pdlab g337/pd/fy1_H_ckh k106, the finale's YES branch: ECL1.75 0x90B9's yellow 'FOOLS,
## YOU HAVE OPENED THE CRYSTAL! ...' stays yellow above DAMAGE 224's HALDOR DIES.; ours drew it green): the colour runs
## of the text a DAMAGE's box began under ([starts of its rows, runs]; [] none), kept for the box's first page, and the
## runs of each page text made from it (_show_page sets them).
var _box_runs: Array = []
var _page_runs := {}
var _box_white := -1      # the page's first row a hit line went to (-1: none yet)
## Chat 122 (DOSBox, 7:23's lizard men: two DAMAGEs, the second one's member saves): the box as the last DAMAGE left
## it and its first white row; a DAMAGE that prints nothing on it shows it as it stood, the hit lines still white.
var _damage_left := []
## Hit lines finished (the party's redraw after each, which blanks the place line) when a page was cut (chat 117,
## DOSBox: 2:9's bugbears, TAKE THE PUNCH: a page cut inside the first hit line keeps the place line and the HP).
var _box_hits := 0
## Main chat 241: the party list as the last hit's redraw left it ([hp, status, ac] each; set at a DAMAGE's start and
## after each hit), which a page cut before the next hit shows (see _party_snap).
var _drawn_snap: Array = []
## Chat 114 (DOSBox, 8:13's rocks): the original prints DAMAGE's hit lines in white under the script's green text,
## the printer's PRESS ANY KEY TO CONTINUE in colour 13, and its party redraw after a hit blanks the place line.
## white_from: the shown text's first white row (-1 none); damage_page: a page with hits is up.
var white_from := -1
## Pools of Darkness (main chat 304; ecl.json rules print_colour; Talonius' Pools eclvm.pas EclPrint, read only): PRINT
## and PRINT_CLEAR draw in the colour bank 0's 0x39 holds as they run (10 when 0 or over 15; the scripts write 14 for
## a speaker's words 778 times, 0 698 times). The colour of the PRINT that began the shown text; -1 the game's green.
## A PRINT appended in another colour draws its own words in it (colour_runs; main chat 307).
var text_colour := -1
## Pools (main chat 307, *seen*: pdlab from p231_inn3 at 7,14 S, ECL1.64 0x8E49's drow, data/c306/pd306/out7_p231_inn3:
## "ON IT. " green, then the appended "'THE LOVELY SASHA ..." yellow on the same row; Talonius' Pools eclvm.pas
## EclPrint, read only): [offset in `text`, colour] where each PRINT in a new colour began, the first [0, text_colour];
## kept with the text they were made for (_runs_text), so a page or any other text has none.
var colour_runs: Array = []
var _runs_text := ""


## The colour runs for a shown text (`s` the text or the part of it from its start); [] when all of it is green
## (a wholly yellow text, the temple's 'ANYTHING ELSE?', keeps its one run; Combat 242).
func colour_runs_of(s: String) -> Array:
	if s == "":
		return []
	if not colour_runs.is_empty() and _runs_text.begins_with(s):
		return colour_runs if colour_runs.size() > 1 or int(colour_runs[0][1]) != 10 else []
	# no runs for this text (a cleared window's one PRINT keeps its colour in text_colour only)
	return [[0, text_colour]] if text_colour >= 0 and text_colour != 10 and text.begins_with(s) else []


## The colour of a text clear_output took from the VM while it stays on screen (main chat 313); -1 none.
var _kept_colour: Array = []


func kept_colour_of(s: String) -> int:
	return int(_kept_colour[1]) if s != "" and not _kept_colour.is_empty() and String(_kept_colour[0]).begins_with(s) else -1


## The colour at an offset of the text the runs were made for.
static func colour_at(runs: Array, at: int) -> int:
	var c := int(runs[0][1])
	for r in runs:
		if int(r[0]) > at:
			break
		c = int(r[1])
	return c
const PARTY_KILLED := "THE ENTIRE PARTY IS KILLED!"
## Chat 122: the page on show is the original's whole-party-killed screen (see _damage); its key ends the game.
var killed_page := false
var press_plain := false     # the page's prompt drawn white on black, not lit (Pools' hit page; _box_line)
var damage_page := false
## Chat 115 (DOSBox: 4:10's fumes, 5:6's altar): the place line a page with hits blanked stays blank after the
## script goes on or stops (PRINT_CLEAR, a YES/NO menu, the walking menu) until something redraws it: a CALL
## 0x2C90, a fight, a new area, a step or turn, SEARCH (main). [x, y, facing] where it went blank; [] none.
var place_blank := []
## Chat 117 (DOSBox, 6:19's dragon fireball, then NEW_ECL 25): a NEW_ECL doesn't redraw the place line: it stays blank
## through the new area's arrival text and menu (the cave's ENTER CAVE / IGNORE CAVE) and comes back with the walking
## screen once that script ends (main clears place_blank at IDLE / DONE while this is set).
var place_back_at_rest := false
## Main sets step_next before the square's script after a step (_finish_move); start() moves it to step_fresh for
## that run. A DAMAGE page in it sets a redraw flag again (step_fresh false).
var step_next := false
## Main sets walk_menu_next before a step attempt's square script (entry 1): start() leaves row24_left = WALK_MENU_LEFT.
var walk_menu_next := false
var step_fresh := false
## Chat 114 (DOSBox, 5:4's kitchen, check 60): DAMAGE's last PRESS <ENTER>/<RETURN> TO CONTINUE stays on row 24 after
## its key (GAME.OVR 0x37CD draws it, nothing clears it); a vertical menu after it leaves row 24 alone, a horizontal
## menu, a question or the walking menu redraws it. The row as left ("" when redrawn).
var row24_left := ""
## The words and the lit one for row24_left = ENC_MENU_LEFT.
var row24_words: Array = []
var row24_lit := 0
## The pages still to show after the one on screen (a "press" menu's next texts).
var _press_queue: Array = []


## Where each PRINT's string begins in `text` (PrintWrap.lines' seams; main chat 197): kept with the text they were
## made for, so any other text (a page, a title, a restored box) has none.
var _seams := PackedInt32Array()
var _seams_text := ""


func seams_of(s: String) -> PackedInt32Array:
	return _seams if s != "" and s == _seams_text else PackedInt32Array()


## Combat 288 (rule who_keeps_cursor): a PRINT_RETURN or PRINT right after the WHO starts from the blanked box, the
## printer's row where the text before the WHO ended. Pools' four locks (ECL1.33 0x9BF0-0x9C01, DOSBox pdlab combat288
## lk2 k13, second look k14; Talonius' Pools eclvm.pas EclWho, read only: ClearRect(1, 17, 38, 22), no cursor move):
## after the three-row menu text, two PRINT_RETURNs and THE DOOR REMAINS LOCKED. on row 21. Ours printed it under the
## prompt, on row 19.
func _who_blank_text() -> void:
	if _who_prev == "" or text != _who_text or not EclScript.rule("who_keeps_cursor"):
		return
	var rows := PrintWrap.lines(_who_prev, 38, seams_of(_who_prev))
	var n := rows.size() - 1
	if rows[n].length() >= 38:
		n += 1
	# a space on each blank row: the walking screen cuts a text's leading line breaks, not its leading spaces
	text = " \n".repeat(n)
	_who_prev = ""


func _box_start() -> void:
	var blank := _who_prev != "" and text == _who_text
	var src := _who_prev if blank else text
	_box_rows = PrintWrap.lines(src, 38, seams_of(src)) if src != "" else PackedStringArray([""])
	_box_row = _box_rows.size() - 1
	if _box_rows[_box_row].length() >= 38:
		_box_row += 1
	if blank:
		# After a Curse WHO: the rows are blank, the printer's row where the text before the WHO left it.
		for i in _box_rows.size():
			_box_rows[i] = ""
	_who_prev = ""
	_box_pages = []
	_box_white = -1
	_page_runs = {}
	_box_runs = []
	var src_runs := colour_runs_of(src) if not blank and src != "" else []
	if not src_runs.is_empty():
		_box_runs = [_row_starts(src, _box_rows), src_runs]
	if _damage_left.size() == 2 and text == _damage_left[0]:
		_box_white = int(_damage_left[1])
	_box_hits = 0
	_drawn_snap = _party_snap()


func _box_page(prompt: String, plain := false) -> void:
	_keep_box_runs()
	var page := [_box_text(), prompt, _drawn_snap if not _drawn_snap.is_empty() else _party_snap(), _box_white, _box_hits] + _page_lit()
	if plain:
		if page.size() > 5:
			page[5] = "plain"
		else:
			page.append("plain")
	_box_pages.append(page)
	_box_rows = PackedStringArray([""])
	_box_row = 0
	_box_white = -1
	_box_runs = []      # a new page starts clear


## The box text's colour runs while its rows begin with the text it began under (see _box_runs).
func _keep_box_runs() -> void:
	if _box_runs.is_empty():
		return
	var starts: Array = _box_runs[0]
	var n := mini(starts.size(), _box_rows.size())
	var seams := PackedInt32Array()
	var at := 0
	for i in _box_rows.size():
		if i > 0:
			if _box_rows[i - 1].length() < 38:
				at += 1
			seams.append(at)
		at += _box_rows[i].length()
	_page_runs[_box_text()] = _rows_runs(_box_rows.slice(0, n), starts.slice(0, n), seams.slice(0, maxi(n - 1, 0)), _box_runs[1])


## The box's rows as one text for the printer (PrintWrap): a row that fills its 38 columns has already moved the
## cursor on, so no newline follows it (main chat 199, check 741, DOSBox: the Cave's gas trap, "GARRET IS HIT FOR 11
## POINTS OF DAMAGE." fills row 18 and ALWYN's hit is on row 20; ours' newline after the full row put it on 21).
func _box_text() -> String:
	var s := ""
	for i in _box_rows.size():
		if i > 0 and _box_rows[i - 1].length() < 38:
			s += "\n"
		s += _box_rows[i]
	return s


func _box_line(line: String) -> void:
	if msg_log != null:
		msg_log.script_line(line)
	var fresh := false
	# Pools (rule page_press_own; main chat 317, *seen*: pdlab data/g317/pd/bd5_H_bd4 k19, Moander's device's DAMAGE
	# 208, 1, 8, 0, 3, the fifth hit line; Talonius' Pools eclmenu.pas EclInflictDamage, read only): a full box waits on
	# the game's own PRESS BUTTON OR ENTER TO CONTINUE, lit as WAIT_KEY's, whichever way the box filled.
	var own := EclScript.rule("page_press_own")
	if _box_row > 5:
		# Pools (rule damage_page_plain; main chat 332, *seen*: pdlab g332 sh1 k04, the Steading's shaman: the hit page
		# before KELVAN's waits on PRESS BUTTON OR ENTER TO CONTINUE in white, not lit; Talonius' Pools eclmenu.pas
		# EclInflictDamage, read only: DisplayAndPause(15, 0) when the cursor is past row 22 before a hit, where the
		# printer's own PauseContinue draws it 0 on 15).
		_box_page(EclScript.press_text() if own else PRESS_TO_CONTINUE, EclScript.rule("damage_page_plain"))
		fresh = true      # the box starts clear at its top row
		if EclScript.rule("damage_page_indent"):
			# Curse (EclInflictDamage, Talonius' Curse, read only; main chat 221, check 874, DOSBox: the tower's note):
			# each hit line is two spaces and the text, printed from column 38, so the spaces wrap it onto a fresh row;
			# a new page clears the box and starts at column 1, so the spaces print there and a 38-column line wraps
			# its last word ("  GARRET IS HIT FOR 18 POINTS OF" / "DAMAGE.").
			line = "  " + line
	var parts := PrintWrap.lines(line, 38)
	for i in parts.size():
		# A new line always moves to the next row; its own wrapped rest only when the part
		# before didn't fill its row (that already moved the cursor).
		if (i == 0 and not fresh) or (i > 0 and parts[i - 1].length() < 38):
			_box_row += 1
		if _box_row > 5:
			_box_page(EclScript.press_text() if own else PRESS_ANY_KEY)
		while _box_rows.size() <= _box_row:
			_box_rows.append("")
		_box_rows[_box_row] = parts[i]
		if _box_white < 0:
			_box_white = _box_row
		if parts[i].length() >= 38:
			_box_row += 1


## Chat 114: the original prints each hit and redraws the party's HP column before the next hit is rolled, so a
## page of hits waiting for its key shows the HP as they stood when that page filled (DOSBox: 8:13's rocks, check
## 87: page 1 RHIANNON and THRENDER GRONE hit, BROTHER SEAN still 10 and PHINEAS 4; ours showed every member's
## end HP on page 1). A page keeps the party's HP and status as they stood ([hp, status] each); the last page
## the end values. Shown by _show_page.
## Main chat 241 (check 1197, DOSBox: Dagger Falls' manor, the gas spore's DAMAGE 192 on ALWYN, GARRET, NESSA, DURGIN, two
## of them blind): and the AC, and a page keeps the list as the last hit's redraw left it (_drawn_snap): the original
## rolls a member's save (Blindness' handler adds 4 to the shown AC) before printing his hit, so a page filled by NESSA's
## line still shows DURGIN's AC 4; ours showed his 8 (Talonius' Curse EclDamage and EclInflictDamage, read only: the
## save, then the pause, then the hit and DisplayParty).
func _party_snap() -> Array:
	var s := []
	for m in party:
		var r: PackedByteArray = (m as PartyMember).raw
		s.append([(m as PartyMember).hp, (m as PartyMember).status, (m as PartyMember).ac, r[0x10D] if r.size() > 0x10D else -1])
	return s


## Curse (damage_lights_current): a page keeps the member the list was lit on when it filled, so a full page waiting
## for its key shows the list before the next hit's redraw (main chat 222, check 874's frame 10, DOSBox: the tower's
## note, page one's FAELAR still lit while GARRET is loaded and waits to be hit; Talonius' Curse EclInflictDamage, read
## only: the box's pause comes before the hit's DisplayParty). Page fields 5 ("killed" or "") and 6 (the lit member).
func _page_lit() -> Array:
	return ["", list_lit] if EclScript.rule("damage_lights_current") else []


func _show_page(page: Array) -> void:
	killed_page = page.size() > 5 and String(page[5]) == "killed"
	press_plain = page.size() > 5 and String(page[5]) == "plain"
	if page.size() > 6:
		list_lit = int(page[6])
	text = page[0]
	text_changed = true
	if _page_runs.has(text):
		_set_runs(text, _page_runs[text])
	white_from = int(page[3]) if page.size() > 3 else -1
	damage_page = white_from >= 0 and (page.size() < 5 or int(page[4]) > 0)
	if damage_page:
		place_blank = [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15, read_byte(PARTY_DIR) & 3]
		place_back_at_rest = false
		# Curse's DAMAGE sets none of the refresh's flags: the script's later refresh leaves the line blank unless
		# something else is pending (rule damage_sets_no_redraw; main chat 219, check 854). Pool keeps chat 115's model.
		damage_seen = true
		if EclScript.rule("damage_sets_no_redraw"):
			dirty_from_damage = not draw_dirty or dirty_from_damage
		else:
			step_fresh = false
		draw_dirty = true
	if page.size() > 2 and (page[2] as Array).size() == party.size():
		for i in party.size():
			(party[i] as PartyMember).hp = page[2][i][0]
			(party[i] as PartyMember).status = page[2][i][1]
			if (page[2][i] as Array).size() > 2:
				(party[i] as PartyMember).ac = page[2][i][2]
			# Main chat 337 (*seen*: pdlab g337/pd/fy1_H_ckh k106, DAMAGE 224 on all six: page one's list shows only
			# HALDOR and ALWYN, its two hits, in red): the list's name colour (game_screen name_color, record +0x10D) as
			# the page's hits left it too; ours drew every member hit later in red already.
			if (page[2][i] as Array).size() > 3 and int(page[2][i][3]) >= 0 and (party[i] as PartyMember).raw.size() > 0x10D:
				(party[i] as PartyMember).raw[0x10D] = int(page[2][i][3])


## Main chat 238 (DOSBox, check 1150: ECL2.3's ceiling climb, AECB-AF7E, five PRINTs over seven rows): a PRINT whose
## string wraps past the box's sixth row with text still to come stops there: the printer shows PRESS ANY KEY TO
## CONTINUE (light magenta, row 24), takes a key, clears the box and goes on with the rest from its top row (both games:
## Talonius' Curse and Pool v1.3 textrend.pas DisplayMessageWindow, read only). Ours kept the whole text and showed its
## last six rows, so the original's page key went to the script's next menu. A string that starts with the cursor
## already past the box (the rows before it filled it) prints over the box from its top without a page: not paged here.
## The rest waiting for the page's key (its text and seams).
var _print_rest: Array = []


## The rows of a text as the printer lays them out, its leading line breaks and trailing blanks cut (as main draws it).
func _print_rows(s: String, seams: PackedInt32Array) -> PackedStringArray:
	var rows := PrintWrap.lines(s, 38, seams)
	while not rows.is_empty() and rows[rows.size() - 1].strip_edges() == "":
		rows.remove_at(rows.size() - 1)
	return rows


## Rows put back into one text with a seam at each row's start, so the printer lays them out as they were: a row short
## of 38 columns ends with a line break, a full one has already moved the cursor on.
func _rows_text(rows: PackedStringArray) -> Array:
	var s := ""
	var seams := PackedInt32Array()
	for i in rows.size():
		if i > 0:
			if rows[i - 1].length() < 38:
				s += "\n"
			seams.append(s.length())
		s += rows[i]
	return [s, seams]


## Where each laid-out row begins in the text it was laid out from (the printer drops the spaces and breaks between rows).
func _row_starts(s: String, rows: PackedStringArray) -> Array:
	var out := []
	var at := 0
	for r in rows:
		var i := s.find(r, at) if r != "" else -1
		if i < 0:
			i = at
		out.append(i)
		at = i + r.length()
	return out


## The colour runs of rows put back into one text (_rows_text; seams: where rows 1.. begin in it), from the runs of the
## text they came from (starts: each row's place there); [] when that text had none.
func _rows_runs(rows: PackedStringArray, starts: Array, seams: PackedInt32Array, runs: Array) -> Array:
	if runs.is_empty():
		return []
	var out := []
	for i in rows.size():
		var at := 0 if i == 0 else seams[i - 1]
		for j in maxi(rows[i].length(), 1):
			var c := -1
			for r in runs:
				if int(r[0]) <= int(starts[i]) + j:
					c = int(r[1])
			if out.is_empty() or int(out[-1][1]) != c:
				out.append([at + j, c])
	return out


## A paged text's runs (main chat 317): its first colour as the text's own.
func _set_runs(s: String, runs: Array) -> void:
	colour_runs = runs
	_runs_text = s
	if not runs.is_empty():
		text_colour = int(runs[0][1])


## After a PRINT (before: the text it was added to; "" for PRINT_CLEAR): pages the box if this string ran past it.
func _print_page(before: String) -> void:
	if text.begins_with("\n") or text.begins_with(" \n"):
		return
	var rows := _print_rows(text, seams_of(text))
	if rows.size() <= 6:
		return
	if before != "":
		var old := _print_rows(before, _seams.slice(0, _seams.size() - 1) if _seams.size() > 0 else PackedInt32Array())
		var old_full := PrintWrap.lines(before, 38, _seams.slice(0, _seams.size() - 1) if _seams.size() > 0 else PackedInt32Array())
		if old.size() > 6:
			return
		if old_full.size() > 6 or (old_full.size() == 6 and old_full[5].length() >= 38):
			return      # the cursor was already past the box: the original prints over it from the top, no page
	var page := _rows_text(rows.slice(0, 6))
	var rest := _rows_text(rows.slice(6))
	# Pools (main chat 317, *seen*: pdlab data/g317/pd/tp1_H_tp k30: block 86's yellow riddle on the page the printer
	# stopped at): the page and the rest keep each PRINT's colour (colour_runs), mapped onto their rows.
	var runs: Array = colour_runs if _runs_text == text and not colour_runs.is_empty() else []
	var starts := _row_starts(text, rows)
	page.append(_rows_runs(rows.slice(0, 6), starts.slice(0, 6), page[1], runs))
	rest.append(_rows_runs(rows.slice(6), starts.slice(6), rest[1], runs))
	_print_rest = rest
	text = page[0]
	_seams = page[1]
	_seams_text = text
	_set_runs(text, page[2])
	# Pools (rule page_press_own; main chat 317, *seen*: pdlab data/g317/pd/tp1_H_tp k30, the Testing Ground's pen at
	# 2,10: ECL1.81's THEY RUN FROM THE PEN. after block 86's riddle filled the box; Talonius' Pools textrend.pas
	# PauseContinue, read only): the printer's page waits on the game's own prompt, lit.
	var press := EclScript.press_text() if EclScript.rule("page_press_own") else PRESS_ANY_KEY
	_show_page([text, press, _party_snap(), -1, 0] + _page_lit())
	_pause_for_menu({}, [press])
	_menu_kind = "press"


## Damage from a script (traps, green slime, falling...), as the original applies it:
## "<NAME> IS HIT FOR n POINTS OF DAMAGE." or "<NAME> DIES." when it is more than 10 past
## the hit points left, each on its own row (_box_line).
func _hurt(m: PartyMember, damage: int) -> void:
	if m.status == PartyMember.STATUS_DEAD:
		return
	# Pools (rule damage_in_play_only; main chat 321, DOSBox pdlab g321 kD2 k07-k08: Taydome's Keep's cloth, ECL1.22
	# 0x8D33 DAMAGE 210, 5, 6, 0, 4, HALDOR unconscious at 0 HP: the original lists five hits, ours hit HALDOR too;
	# second look Talonius' Pools eclmenu.pas EclInflictDamage, read only: only a member in play, i.e. OKAY or ANIMATED).
	if EclScript.rule("damage_in_play_only") and m.status not in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED]:
		return
	_box_line("%s DIES." % m.name if m.hp + 10 < damage else "%s IS HIT FOR %d POINTS OF DAMAGE." % [m.name, damage])
	# The original's damage routine (START.EXE 0xBA:0x2228, called from GAME.OVR 0x96BF), as in a fight
	# (combat.gd): HP at or above the damage just drops (to 0: unconscious); short of it, the excess decides:
	# more than 9 dead, else dying; an ANIMATED member brought to 0 dies; down, dying and dead keep 0 HP.
	# Chat 61, check 87 (8:13's rocks: PHINEAS, 4 HP, hit for 5: dying in the original's save; ours had
	# him unconscious, and a member killed outright kept a negative HP).
	# ... and one left in any status but OKAY or ANIMATED (the set at 0xBA:0x2208) is out of the fight: record +0x10D 0
	# (0xBA:0x22E1; main chat 135, checks 87, 88, 121, 456: PHINEAS dying from the rocks and the slings, ARN killed by
	# the hedge, THRENDER GRONE in 4:2; ours kept 1), with 0 HP (0x22EA; chat 150: a member down with HP left too).
	m.take_damage(damage)
	_box_hits += 1
	_drawn_snap = _party_snap()
	if EclScript.rule("damage_lights_current") and selected >= 0:
		# Curse: each hit redraws the party list on the current member (Talonius' Curse EclInflictDamage, DisplayParty
		# (curChar), read only; main chat 199, check 741, DOSBox: the Cave's gas trap after a LOAD_CHAR walk past the
		# party's end lights FAELAR).
		list_lit = selected


## The head portrait for the next PICTURE (0x6DE1; 255 a plain picture). Death Knights has no such cell (rule
## no_picture_head; Talonius' Pools eclvm.pas ShowPicture, read only: no head; DOSBox lab combat223: the original's
## saves keep the cell 0 and its pictures plain): always plain.
func _picture_head_cell() -> int:
	return 255 if EclScript.rule("no_picture_head") else read_byte(PICTURE_HEAD)

## EXIT puts the walking member back without redrawing the party list (main chat 222, rule exit_keeps_list): the list
## stays lit as the script last drew it until the walking loop draws it again (main.gd's after_lit).
func _restore_pick_keep_list() -> void:
	var shown := list_lit
	_restore_pick()
	if EclScript.rule("exit_keeps_list") and shown >= 0 and party != null and shown < party.size() and shown != selected \
			and not (arrival_list and running_entry == 4):
		after_lit = shown


## The original's saving throw (GAME.OVR 0x2BC4D, the same one fights use: Combat's `_save`): a natural 1
## fails and a natural 20 saves whatever the bonus (chat 61; ours had added the bonus to every roll).
func _save_roll(m: PartyMember, bonus: int, kind: int) -> bool:
	var need: int = m.saves[clampi(kind, 0, 4)] if m.saves.size() == 5 else 20
	var d := _ri(1, 20)
	if d == 1:
		return false
	if d == 20:
		return true
	# The condition-12 handlers (Shield, Blind, Bestow Curse) change the roll and the shown AC; a total below 0
	# wraps (a byte) and is made (Combat Chat 112, check 741's gas trap).
	# The readied items' save bonus (RollSavingThrow's saveBonus; main chat 201, check 757: NESSA's Ring of Prot. +3).
	var t := d + bonus + m.item_save + CombatSpells.racial_save_bonus(m, clampi(kind, 0, 4)) + CombatSpells.ecl_save_handlers(m)
	return t < 0 or t >= need


func _random_member() -> PartyMember:
	return party[_ri(0, party.size() - 1)] if not party.is_empty() else null


func _damage(a: Array) -> void:
	var flags := _value(a[0])
	var count := _value(a[1])
	var size := _value(a[2])
	var plus := _value(a[3])
	var extra := _value(a[4])
	var roll := func() -> int:
		var t := plus
		for i in count:
			t += _ri(1, maxi(size, 1))
		return t
	# Silver Blades (rule damage_rolls_per_member; main chat 252, Talonius' Silver Blades eclvm.pas EclDamage, read only):
	# no roll first: the member is picked, then each branch rolls, the whole party's once a member (before its save), the
	# volley's once an attack before its target. Pool and Curse roll once here.
	var per_member := EclScript.rule("damage_rolls_per_member")
	var damage: int = 0 if per_member else roll.call()
	_box_start()
	# The original picks a random member right after the damage roll whenever 0x40 (the whole
	# party) is off, whatever the form: one Random(party size) the volley form and the selected
	# member's form never use (GAME.OVR 0x354C-0x355E; trace of 5:3's gate, chat 42).
	var picked: PartyMember = null if flags & 0x40 else _random_member()
	if flags & 0x80:
		# Bits 0-4 are the save bonus (GAME.OVR 0x3570; chat 61: no separate 0x10 "always hurt", which ours had;
		# no DAMAGE in Pool sets 0x80 and 0x10 together), 0x20 no save for the whole party, 0x40 the whole party.
		# Death Knights (rule damage_half_on_save, Combat 234): bits 0-3 are the save bonus and 0x10 halves the
		# damage of a member who makes the save (rounded down).
		var half_rule := EclScript.rule("damage_half_on_save")
		var bonus := flags & (0x0F if half_rule else 0x1F)
		var kind := extra & 7
		# Curse: 0x10 also hurts a member who made the save (the save is still rolled; content/<game>/ecl.json rules).
		var full := (flags & 0x10) != 0 and EclScript.rule("damage_full_on_save")
		var half := (flags & 0x10) != 0 and half_rule
		if flags & 0x40:
			for m in party.duplicate():
				if per_member:
					damage = roll.call()
				if flags & 0x20 or not _save_roll(m, bonus, kind) or full:
					_hurt(m, damage)
				elif half:
					_hurt(m, int(damage / 2.0))
		elif extra & 0x80:
			if per_member:
				damage = roll.call()
			var m := selected_member()
			if m != null and (kind == 0 or not _save_roll(m, bonus, kind - 1) or full):
				_hurt(m, damage)
			elif m != null and half:
				_hurt(m, int(damage / 2.0))
		else:
			if per_member:
				damage = roll.call()
			var m := picked
			if m != null and (not _save_roll(m, bonus, kind) or full):
				_hurt(m, damage)
			elif m != null and half:
				_hurt(m, int(damage / 2.0))
	else:
		for i in flags:
			if per_member:
				damage = roll.call()
			var m := _random_member()
			if m == null:
				break
			var d := _ri(1, 20)
			if d > 1 and (d == 20 or d + extra > 60 - m.ac):
				_hurt(m, damage)
			if not per_member:
				damage = roll.call()
	var standing := false
	for m in party:
		if m.status == PartyMember.STATUS_OKAY:
			standing = true
	_keep_box_runs()
	text = _box_text()
	text_changed = true
	if not standing and not party.is_empty():
		# Chat 122 (GAME.OVR 0x371B-0x37DF; DOSBox, 7:23's wrong password, DAMAGE 224 on all six): the boxes that
		# filled wait as any DAMAGE's (PRESS ANY KEY TO CONTINUE); the last one is drawn but not waited on; then the
		# screen is cleared to one frame, THE ENTIRE PARTY IS KILLED! at its top left, and after 3 s PRESS
		# <ENTER>/<RETURN> TO CONTINUE waits for a key; the original then quits to DOS (ours: PROGRAM 3, the
		# fallen party's screen). Ours skipped both screens.
		_damage_left = []
		_press_queue = _box_pages
		_press_queue.append([PARTY_KILLED, PRESS_TO_CONTINUE, _party_snap(), -1, 0, "killed"] + _page_lit().slice(1))
		_box_pages = []
		_drawn_snap = []
		var first: Array = _press_queue.pop_front()
		_show_page(first)
		_pause_for_menu({}, [first[1]])
		_menu_kind = "press"
		return
	# The original always ends DAMAGE with "PRESS <ENTER>/<RETURN> TO CONTINUE" on row 24 and
	# waits for a key (any key: GetKey), whoever was hit (GAME.OVR 0x37CD-0x37DF, START.EXE
	# 0x709:0xBF5; chat 43, 5:3's boulders); full boxes before it wait the same way.
	_damage_left = [text, _box_white]
	_press_queue = _box_pages
	# Death Knights (Combat 221, rule damage_press_own; DOSBox lab combat221 f/g22, g32: ECL2.49's DAMAGE 5, 2, 6, 0, 55 and
	# DAMAGE 160, 8, 6, 0, 128 end on PRESS BUTTON OR ENTER TO CONTINUE): the game's own prompt there.
	var last_press := EclScript.press_text() if EclScript.rule("damage_press_own") else PRESS_TO_CONTINUE
	_press_queue.append([text, last_press, _party_snap(), _box_white, _box_hits] + _page_lit())
	_box_pages = []
	_drawn_snap = []
	var page: Array = _press_queue.pop_front()
	_show_page(page)
	_pause_for_menu({}, [page[1]])
	_menu_kind = "press"


## ROB everyone (or the selected member): coins scaled down by the percentage taken, and
## each item lost with a chance (GAME.OVR 0x92C3, called once per member: a d100 at or under
## the chance takes the item; after a heavy item the chance stays lower for the rest of that
## member's items: -90 for one over 255, -50 for one over 24; the next member starts again).
## The original's handler (0x2AF7) reads the second operand twice: the items' chance is the
## coins' percentage and the third operand is never read (2:20's PAY, `ROB 1, 50, 0`, takes
## items half the time).
func _rob(a: Array) -> void:
	var keep := 100 - _value(a[1])      # the percentage kept: CoinPile.real48_keep (Combat Chat 35)
	var victims: Array = party if _value(a[0]) != 0 else [selected_member()]
	for m in victims:
		if m == null:
			continue
		var chance := _value(a[2]) if EclScript.rule("rob_item_chance_third") else _value(a[1])
		for i in m.money.size():
			m.money[i] = CoinPile.real48_keep(m.money[i], keep)
		var kept: Array[GameItem] = []
		for it in m.items:
			if it.weight > 255:
				chance = chance - 90 if chance > 90 else 0
			elif it.weight > 24:
				chance = chance - 50 if chance > 50 else 0
			if _ri(1, 100) > chance:
				kept.append(it)
		m.items = kept


## PARTY_CHECK field, effect, a, b, c, d (GAME.OVR 0x217B, its writer 0x211D): for a field
## the party's worst, best and average into a, b, c and 0 into d; for field 0 whether anyone
## is under the effect, into d (a and b 0). The original knows two fields only: [6BA7]
## (record +0x79, find / remove traps) and [6C1B] (record +0x11C, movement); any other
## writes nothing.
func _party_check(a: Array) -> void:
	if EclScript.rule("party_check_silver"):
		_party_check_silver(a)
		return
	if int(a[0].type) == 0x00:
		# PARTY_CHECK 0, <effect>, ..., dest: is anyone under that spell effect (19, the
		# traps scripts test it before their thief-skill rolls)? 1 or 0 in the last operand.
		# The original writes 0, 0, then c from an unset stack byte (left as it is here), then d.
		var found := 0
		for m in party:
			if (m as PartyMember).has_affect(_value(a[1])):
				found = 1
		_write(a[2], 0)
		_write(a[3], 0)
		_write(a[5], found)
		return
	var addr := int(a[0].value)
	if addr != 0x6BA7 and addr != 0x6C1B:
		return
	var off := addr - CHAR_WINDOW
	var keep := selected
	var lo := 255
	var hi := 0
	var total := 0
	for i in party.size():
		selected = i
		var v := _char_get(off) & 0xFF
		lo = mini(lo, v)
		hi = maxi(hi, v)
		total += v
	selected = keep
	_write(a[2], lo)
	_write(a[3], hi)
	_write(a[4], total / maxi(party.size(), 1))
	_write(a[5], 0)


## Silver Blades' PARTY_CHECK (rule party_check_silver; main chat 259, Talonius' Silver Blades eclvm.pas EclCheckParty,
## read only): the key is a character-window cell (0x6B00 + the field; a type-0 operand is the effect search) and the
## second operand an effect id, a race or a level floor. Into a, b, c, d it writes the least, the most, the mean and a
## found flag, every member counted: 0x19 Charisma, 0xA5-0xAC the thief skills, 0x9F the movement; 0x72 (the race)
## finds a member of race `effect` in Silver Blades' numbers (3 dwarf: ECL2.49-51's trapdoors, THE DWARF NOTICES), a
## and b 255 and 0, c left as it is (the original's unset stack byte); 0xC9-0xD0 a class level (an active earlier
## class's level instead when higher) at or over the floor for the least and most, as signed bytes against 255 and 0,
## so the least stays 255 (ECL3.80 and 3.82 keep the ranger's most); the effect search writes 0, 0, 0 and the flag. Any
## other key writes nothing.
func _party_check_silver(a: Array) -> void:
	var key := int(a[0].value) - CHAR_WINDOW if int(a[0].type) == 0x01 else _value(a[0])
	var arg := _value(a[1]) & 0xFF
	if key == 0:
		var found := 0
		for m in party:
			if (m as PartyMember).has_affect(arg):
				found = 1
				break
		_write(a[2], 0)
		_write(a[3], 0)
		_write(a[4], 0)
		_write(a[5], found)
		return
	var lv := {0xC9: 5, 0xCA: 0, 0xCB: 6, 0xCC: 2, 0xCF: 3, 0xD0: 4}
	if key != 0x19 and key != 0x72 and key != 0x9F and not (key >= 0xA5 and key <= 0xAC) and not lv.has(key):
		return
	var keep := selected
	var lo := 255
	var hi := 0
	var total := 0
	var found := 0
	for i in party.size():
		selected = i
		var m := party[i] as PartyMember
		if key == 0x72:
			if _char_get(0x72) & 0xFF == arg:
				found = 1
				break
			continue
		var v := 0
		if lv.has(key):
			var c: int = lv[key]
			v = m.level_in(c)
			if SilverRules.old_level(m, c) > v and SilverRules.earlier(m, 7) != 0:
				v = SilverRules.old_level(m, c)
			total += v
			var sv := v if v < 128 else v - 256
			if sv >= (arg if arg < 128 else arg - 256):
				if sv < (lo if lo < 128 else lo - 256):
					lo = v & 0xFF
				if sv > (hi if hi < 128 else hi - 256):
					hi = v & 0xFF
			continue
		v = (m.cached_move() if key == 0x9F else _char_get(key)) & 0xFF
		lo = mini(lo, v)
		hi = maxi(hi, v)
		total += v
	selected = keep
	_write(a[2], lo)
	_write(a[3], hi)
	if key != 0x72:
		_write(a[4], (total / party.size()) & 0xFF if party.size() > 0 else 0)
	_write(a[5], found)


## Pools of Darkness' bank 0 (rule byte_bank; content/pools/ecl.json puts it at BYTE_BANK, memory no Pool cell names,
## and its named cells on the engine's own): a 1024-byte record, not 16-bit cells. A read or write is one byte for
## operand type 0x01 and two, little-endian and spilling into the next address, for 0x03 and 0x81 (Talonius' Pools
## eclmenu.pas ReadGbvm / WriteGbvm, read only; docs/pools-changes.md 4.2). A write's width is its destination
## operand's type. Main chat 301; no Pools script runs in ours yet.
const BYTE_BANK := 0xD000


static func _in_byte_bank(addr: int) -> bool:
	if addr >= CHAR_WINDOW and addr < CHAR_WINDOW + 0x200:
		return EclScript.rule("window_raw")     # Pools' window: its widths as bank 0's
	return addr >= BYTE_BANK and addr < BYTE_BANK + 0x400 and EclScript.rule("byte_bank")


## Pools (ecl.json rule detect_magic_cell; Combat 273, *seen*: DOSBox lab combat273 c273dal, c273p10: Myth Drannor's
## alcove, ECL1.66 0x9276 COMPARE [0010], 1, from a lab copy with the bank's byte [0010] 1 (peeked 1 after the step):
## the original showed the elf's menu, DETECT MAGIC / APPROACH / CHARGE / LEAVE, as for 0; ours read the byte and took
## YOU PENETRATE THE RAKSHASA'S ILLUSION.): a script's read of that cell answers 1 while any creature has Detect Magic's
## effect, else 0; a write still goes to the bank (Talonius' Pools eclmenu.pas ReadGbvm, bank offset 0x0F, read only).
## ECL1.66's elf (0x8CC3) and alcove, and ECL1.69 read it.
func _detect_magic_addr() -> int:
	var c = EclScript.rule_value("detect_magic_cell")
	return EclScript.to_engine(String(c).hex_to_int()) if c != null else -1


func _value(a: Dictionary) -> int:
	var t: int = a.type
	match t:
		0x00, 0x02, 0x04:
			return int(a.value)
		0x01, 0x03:
			var addr := int(a.value) & 0xFFFF
			if addr == _detect_magic_addr():
				return 1 if PartyMember.party_detects_magic(party) else 0
			if _in_byte_bank(addr):
				return read_byte(addr) if t == 0x01 else read_byte(addr) | (read_byte(addr + 1) << 8)
			return read_var(addr)
		0x05:
			return read_byte(int(a.value))
	return 0


func _string(a: Dictionary) -> String:
	var t: int = a.type
	if t == 0x80:
		return a.value
	if t == 0x81 or t == 0x01:
		var s := ""
		var addr := int(a.value)
		if addr == CHAR_WINDOW and EclScript.rule("window_raw"):
			# Pools: a string read at 0x401 is the current member's name (eclmenu.pas, read only; main chat 301).
			return selected_member().name if selected_member() != null else ""
		while read_byte(addr) != 0 and s.length() < 256:
			s += char(read_byte(addr))
			addr += 1
		return s
	return str(_value(a))


## PRINT's and PRINT_CLEAR's operand: a byte variable (type 0x01) prints its number, as a word's does; only 0x81 is a
## string in memory (chat 128, DOSBox: 3:0's YOU OVERHEAR TAVERN TALE 18 and 1:18's count before RUSH TO ATTACK.,
## PRINT [6E7E] and PRINT_CLEAR [6E79], the game's only two; ours read the byte as a string and printed nothing).
func _print_string(a: Dictionary) -> String:
	if int(a.type) == 0x01:
		return str(_value(a))
	return _string(a)


func _write(dest: Dictionary, value: int, offset: int = 0) -> void:
	var t: int = dest.get("type", -1)
	var addr: int = int(dest.get("value", 0)) + offset
	if (t == 0x01 or t == 0x03 or t == 0x81) and _in_byte_bank(addr & 0xFFFF):
		if _in_window(addr & 0xFFFF):
			_char_set_raw((addr & 0xFFFF) - CHAR_WINDOW, value & 0xFFFF)     # Pools' window: once, the whole value
			return
		write_byte(addr, value & 0xFF)     # Pools: a byte, and a word's high byte into the next address
		if t != 0x01:
			write_byte(addr + 1, (value >> 8) & 0xFF)
		return
	if t == 0x01 or t == 0x03 or t == 0x05 or t == 0x81:
		write_var(addr, value)


func _write_string(dest: Dictionary, s: String) -> void:
	var addr := int(dest.value)
	if addr == CHAR_WINDOW and (EclScript.rule("window_writes_name") or EclScript.rule("window_raw")) and selected_member() != null:
		selected_member().name = s     # Curse: the current member's name (rule window_writes_name)
		return
	for i in s.length():
		write_byte(addr + i, s.unicode_at(i))
	write_byte(addr + s.length(), 0)


# ---------------------------------------------------------------- execution

func _jump(a: Dictionary) -> void:
	pc = int(a.value) - EclScript.BASE


func _fail(message: String) -> void:
	error = message
	state = State.ERROR


## Silver Blades' 0x41 AWARD EXPERIENCE (rule award_experience; main chat 252, Talonius' Silver Blades eclvm.pas
## EclAwardExperience, read only): the first operand 0 the current member, else the whole party; the total (a word) is
## divided by each member's non-zero class levels (cleric to knight, record 0x96..0x9D) and added while the member is in
## play (0x10D). The message clears the text box first, then the game-speed pause (PauseOnly, as DELAY).
func _award_experience(a: Array) -> void:
	if _wait_typing():
		return
	var whole := _value(a[0]) != 0
	# Pools of Darkness (rule award_experience_times 100; main chat 311, DOSBox: Myth Drannor's skeleton, GIVE_EXP 1, 500
	# gave HALDOR 50000; Talonius' Pools eclvm.pas EclAwardExperience, read only): the amount is in hundreds.
	var total := (_value(a[1]) & 0xFFFF) * int(EclScript.rule_value("award_experience_times", 1))
	var who: Array = party if whole else ([selected_member()] if selected_member() != null else [])
	for m in who:
		var pm := m as PartyMember
		var classes := 0
		# Main chat 276, Champions: the knight's levels are the engine's eighth (0x9D; record.json), so all eight
		# count (Pool's and Silver Blades' eighth is never set). DOSBox, the Southern Outpost's ragged man (ECL2.68
		# 8ADE GIVE_EXP 1, 1000): SIR LOIN, a knight, 101905 -> 102905; ours gave him nothing (no class counted).
		for i in 8:
			if pm.raw.size() > 0x96 + i and pm.raw[0x96 + i] > 0:
				classes += 1
		if classes > 0 and pm.raw.size() > 0x10D and pm.raw[0x10D] != 0:
			pm.experience += total / classes
			LevelFlag.refresh(pm)     # Death Knights: the can-level-up byte set again (Pools eclvm.pas)
	# Pools (rule award_redraws_list; main chat 311, DOSBox: the skeleton's NO after the rocks' page lit NACACIA): a party
	# award draws the party list again, lit on the walking member (EclAwardExperience's DisplayParty(currentChar)).
	if whole and EclScript.rule("award_redraws_list"):
		list_lit = selected
		after_lit = -1
	var msg := "Congratulations the party gains experience!" if whole or who.is_empty() \
			else "Congratulations %s gains experience!" % (who[0] as PartyMember).name
	if EclScript.rule("give_exp_text_40"):
		# Combat 232 (Death Knights, ecl.json give_exp_text_40; DOSBox lab combat232 f/zc0, zc1, zd0: ECL2.50 0x967C GIVE_EXP
		# 1, 50000 after the death dragon's treasure prints CONGRATULATIONS THE PARTY GAINS / EXPERIEN, its first 40
		# characters): the message goes through a 40-character string. Ours printed EXPERIENCE!.
		msg = msg.left(40)
	if msg_log != null:
		msg_log.script_text(msg, true)
	text = msg
	white_from = -1
	# Pools (main chat 315, *seen*: pdlab from p166a_vala_entrance, Vala at 2,6, ECL1.37 0x866C GIVE_EXP 1, 500 after her
	# yellow question, frame va2 k11; Talonius' Pools eclvm.pas EclAwardExperience, read only: DisplayMessageWindow in
	# colour 10): green whatever 0x39 holds. Ours drew it yellow.
	text_colour = 10 if _print_colour() >= 0 else -1
	colour_runs = []
	print_chars = typed_chars(msg)
	typewriter = false
	text_changed = true
	_note_shown()
	_print_page("")
	state = State.WAIT
	delay_chars = print_chars
	print_chars = 0


## Death Knights' TREASURE (rule treasure_item_ids; Combat 212, GAME.OVR 0x2150, Talonius' Pools of Darkness eclvm.pas
## EclTreasure, read only): three coin counts (the record's three money words: steel, gems, jewelry here), a count and that
## many item ids into ITEM0.DAX block 1's 17-byte definitions (from 1; type 255 or past the end: none). Each item goes to
## the list's head, so the last named comes first. The list number 254 tells the fight's end to take treasure_items.
## DOSBox (ECL1.36 0x89B5 TREASURE 0, 0, 0, 1, 76: the commander's gift, item 76 a +1, the results page 80 each of five).
## Pools (ecl.json rule treasure_adds): a TREASURE adds to the coins and list already made since the last fight, shop or
## CLEAR_MON (Talonius' Pools eclvm.pas EclTreasure, read only; DOSBox Combat 272, the Web's forest village at 8,8, ECL1.83
## 0x929C-0x92B2: three TREASUREs, 1 item, 1 item, 2 items, all on the pile and all their pluses in the share, 2967 each;
## ours kept the last one's two, 2567). Death Knights starts them again (not seen).
static var _item_defs := PackedByteArray()


func _treasure_by_ids(a: Array) -> void:
	var adds := EclScript.rule("treasure_adds") and treasure.size() == 8 and int(treasure[7]) == 254
	var before: Array = treasure.duplicate()
	treasure = [0, 0, 0, 0]
	for i in 3:
		treasure.append((_value(a[i]) if i < a.size() else 0) + (int(before[4 + i]) if adds else 0))
	treasure.append(254)
	if not adds:
		treasure_items = []
	if _item_defs.is_empty() and GameItem.names_path != "":
		var dax := DaxFile.open(GameItem.names_path.path_join("ITEM0.DAX"))
		if dax != null and dax.blocks.has(1):
			_item_defs = dax.blocks[1]
	# Pools: an id of shop_tables' random_id (255) is a random scroll made at once, as the shop's (Talonius' Pools eclvm.pas
	# EclTreasure, eclmenu.pas EclBuildRandomScroll, read only: a +1 scroll, so its 400 count in the share; main 331's
	# Kimarr, ECL1.22 0x95F9 TREASURE 300, 1, 0, 4, 50, 126, 231, 255: the original's 8658 each, ours 8591 without it).
	var shop_cfg: Dictionary = GameData.game().get("shop_tables", {})
	for i in range(4, a.size()):
		var id := _value(a[i])
		if shop_cfg.has("random_scroll") and id == int(shop_cfg.get("random_id", -1)):
			if _pools_image.is_empty() and GameItem.names_path != "":
				_pools_image = Exepack.unpack(GameData.read_bytes(GameItem.names_path.path_join(String(shop_cfg.get("exe", "GAME.EXE")))))
			treasure_items.push_front(GameItem.from_definition(_random_scroll(shop_cfg.random_scroll, _pools_image)))
			continue
		var at := (id - 1) * 17
		if id < 1 or id == 255 or at + 17 > _item_defs.size() or _item_defs[at] == 255:
			continue
		treasure_items.push_front(GameItem.from_definition(_item_defs.slice(at, at + 17)))


## Death Knights' SHOP (0x3C, one operand; Combat 213, GAME.OVR 0x30EF): shop n (1-8, anything else 1) lists ITEM0's
## definitions by the ids in START.EXE's data segment (game.json shop_tables: DS:first+n the first index, DS:count+n
## how many, DS:ids+i the ids), each made the list's head, so the last comes first; the definition's byte 7 keeps its
## top five bits. A price of 0 is 1 in the list (DOSBox: the list in memory holds 1 where ITEM0 holds 0; the price
## scale is the script's 0x7F6D as Curse's). DOSBox: ECL1.36 0x9109 SHOP 1, the outpost's weapons store, 15 items
## BANDED MAIL first, 4 DARTS last (lab combat213 o_s2.png).
var _shop_from_table := false


func _shop_by_table(n: int) -> void:
	var cfg: Dictionary = GameData.game().get("shop_tables", {})
	treasure = [0, 0, 0, 0, 0, 0, 0, 254]
	treasure_items = []
	if cfg.has("last_at"):
		_shop_by_slots(n, cfg)
		_shop_from_table = true
		state = State.SHOP
		return
	var exe := GameData.read_bytes(GameItem.names_path.path_join("START.EXE")) if GameItem.names_path != "" else PackedByteArray()
	var base := String(cfg.get("ds_file", "")).hex_to_int()
	if cfg.is_empty() or exe.is_empty() or base <= 0:
		_note("no shop table")
	else:
		if n < 1 or n > 8:
			n = 1
		var first: int = exe[base + String(cfg.first).hex_to_int() + n]
		var count: int = exe[base + String(cfg.count).hex_to_int() + n]
		if _item_defs.is_empty():
			var dax := DaxFile.open(GameItem.names_path.path_join("ITEM0.DAX"))
			if dax != null and dax.blocks.has(1):
				_item_defs = dax.blocks[1]
		for i in range(first, first + count):
			var id: int = exe[base + String(cfg.ids).hex_to_int() + i]
			var at := (id - 1) * 17
			if id < 1 or at + 17 > _item_defs.size() or _item_defs[at] == 255:
				continue
			var def := _item_defs.slice(at, at + 17)
			def[7] = def[7] & 0xF8
			treasure_items.push_front(GameItem.from_definition(def))
	_shop_from_table = true      # no shop flag: DKK's SHOP sets none (close_shop leaves the cell alone)
	state = State.SHOP


## Pools' SHOP (Combat 239; game.json shop_tables with last_at; Talonius' Pools eclvm.pas EclShop, read only): shop n
## (1 to `shops`, anything else 1) runs over the slots first_at[n - 1] to last_at[n - 1] (both counted, from 1) of the
## unpacked GAME.EXE's slot list (slots_at), each slot an ITEM0 block 1 id as Death Knights', made the list's head;
## a slot of random_id is a scroll made at once (random_scroll: the definition's fields and three spells, each a
## d<spell_die> rolled again until its entry in the spell table at spells_at has the class byte spell_class).
## Main 308's request: ECL1.16 0x908F SHOP 8, Ohlo's Mystic Devices (DOSBox data/c307/pd307 buy_p163b_phlan_camp).
static var _pools_image := PackedByteArray()


func _shop_by_slots(n: int, cfg: Dictionary) -> void:
	if _pools_image.is_empty() and GameItem.names_path != "":
		_pools_image = Exepack.unpack(GameData.read_bytes(GameItem.names_path.path_join(String(cfg.get("exe", "GAME.EXE")))))
	var img := _pools_image
	var first_at := String(cfg.get("first_at", "")).hex_to_int()
	var last_at := String(cfg.last_at).hex_to_int()
	var slots_at := String(cfg.get("slots_at", "")).hex_to_int()
	if img.is_empty() or first_at <= 0 or slots_at <= 0 or last_at + 11 > img.size():
		_note("no shop table")
		return
	if n < 1 or n > int(cfg.get("shops", 11)):
		n = 1
	if _item_defs.is_empty():
		var dax := DaxFile.open(GameItem.names_path.path_join("ITEM0.DAX"))
		if dax != null and dax.blocks.has(1):
			_item_defs = dax.blocks[1]
	for slot in range(img[first_at + n - 1], img[last_at + n - 1] + 1):
		var id: int = img[slots_at + slot - 1]
		var def := PackedByteArray()
		if id == int(cfg.get("random_id", -1)):
			def = _random_scroll(cfg.get("random_scroll", {}), img)
		else:
			var at := (id - 1) * 17
			if id >= 1 and at + 17 <= _item_defs.size():
				def = _item_defs.slice(at, at + 17)
		if def.size() < 17 or def[0] == 255:
			continue
		def[7] = def[7] & 0xF8
		treasure_items.push_front(GameItem.from_definition(def))


func _random_scroll(r: Dictionary, img: PackedByteArray) -> PackedByteArray:
	var def := PackedByteArray()
	def.resize(17)
	def[0] = int(r.get("type", 0))
	var names: Array = r.get("names", [])
	for i in mini(names.size(), 3):
		def[1 + i] = int(names[i])
	def[4] = int(r.get("plus", 0))
	def.encode_u16(9, int(r.get("weight", 0)))
	def.encode_u16(12, int(r.get("value", 0)))
	var die := int(r.get("spell_die", 0))
	var at := String(r.get("spells_at", "")).hex_to_int()
	var stride := int(r.get("spell_stride", 16))
	var want := int(r.get("spell_class", 2))
	if die < 1 or at <= 0 or at + die * stride > img.size():
		return def
	for k in 3:
		var spell := 0
		for _tries in 10000:
			spell = _ri(1, die)
			if img[at + (spell - 1) * stride] == want:
				break
		def[14 + k] = spell
	return def


## A length-prefixed string of START.EXE at a file offset (hex; "" for none), cached by offset.
static var _exe_strings := {}


func _exe_string(at_hex: String) -> String:
	if at_hex == "" or GameItem.names_path == "":
		return ""
	if not _exe_strings.has(at_hex):
		# "FILE:0x..." reads another file of the game's (Pools: GAME.OVR, which has no START.EXE; main chat 307).
		var file := at_hex.get_slice(":", 0) if at_hex.contains(":") else "START.EXE"
		var exe := GameData.read_bytes(GameItem.names_path.path_join(file))
		var at := at_hex.get_slice(":", 1).hex_to_int() if at_hex.contains(":") else at_hex.hex_to_int()
		var out := ""
		if at > 0 and at < exe.size():
			out = exe.slice(at + 1, mini(at + 1 + exe[at], exe.size())).get_string_from_ascii()
		_exe_strings[at_hex] = out
	return _exe_strings[at_hex]


func _note(message: String) -> void:
	notes.append(message)


## Opcodes with no visible effect here yet (sprites, sound, party checks...).
const QUIET := [
	"SOUND", "PLAY_SOUND", "UNUSED_1F", "UNUSED_42", "UNKNOWN_44", "UNKNOWN_48",
	"UNKNOWN_49", "UNKNOWN_4A", "UNKNOWN_4B", "FOR_START", "FOR_REPEAT", "PICTURE2",
	# Death Knights' 0x29 (Combat 212: GAME.OVR 0x30E6 only steps past itself).
	"ENCOUNTER_NOP"]


func _exec(ins: Dictionary) -> void:
	var a: Array = ins.args
	var op := String(ins.op)
	# Chat 117 (DOSBox, 8:13's boulder: YES NO comes 3.3 s after A BOULDER BLOCKS OFF THE PASSAGE. starts, once it has
	# typed, with row 24 as left meanwhile): the original types a PRINT before the next op runs, so a menu, a question
	# or an input after a text waits that text's typing time; ours showed the menu with the text at once.
	if op in WAITS_FOR_TEXT and _wait_typing(true):
		return
	var prev_op := _prev_op
	_prev_op = op
	if op in QUIET:
		return
	if op in ["PICTURE", "NEW_ECL", "LOAD_AREA_MAP", "LOAD_AREA_DECO", "COMBAT"]:
		# Pools (ecl.json picture_keeps_place; main chat 331, *seen*: pdlab, Kimarr's keep after his fight, ECL1.22 0x97AB:
		# the script writes 12,2 W, CALL 1, CALL 2 steps to 11,2, PICTURE 130: the pages show "12,2 W", g331 kl1 k29 and
		# kl2 k31; Talonius' Pools eclvm.pas ShowPicture, read only, draws the picture alone): a picture is no redraw of
		# the place line, so a script's step before it stays unshown.
		if not (op == "PICTURE" and _value(a[0]) == 255 and not gfx_shown and sprite_id < 0) \
				and not (op == "PICTURE" and _value(a[0]) != 255 and EclScript.rule("picture_keeps_place")):
			view_redrawn = true
			if op == "COMBAT":
				draws_seen += 1    # the fight's screen ends with the walking screen drawn again (not NEW_ECL's or a picture's)
		if op == "COMBAT":
			gfx_shown = true
		if op != "COMBAT" and (op != "PICTURE" or _value(a[0]) != 255):
			dirty_from_damage = false
			draw_dirty = true   # a fight's end redraws the screen whole (DOSBox, 4.34's pouch: no redraw after it)
			if op != "PICTURE":
				dirty_kept = true
			else:
				ecl_gfx = true
		elif op == "PICTURE" and EclScript.rule("picture_off_clears_redraw") and ecl_gfx \
				and (prev_ifc != 4 or ifc_state == 4):
			# See dirty_kept.
			ecl_gfx = false
			if not dirty_kept:
				draw_dirty = damage_seen
				dirty_from_damage = damage_seen
		if _box_blank:
			_box_blank = false
			_box_blank_kept = false
			view_blank = false
	if op == "COMBAT":
		view_held = -1
		picture_up = false      # GAME.OVR 0x24E1 clears DS:0x84C8-9 after the fight (0x261F)
	match op:
		"EXIT":
			# Chat 117 (DOSBox, 8:13's boulder NO, 4:2's well): the text printed since the script last stopped types
			# before the walking menu comes back; row 24 keeps what was left there meanwhile (blank after a menu's
			# choice, DAMAGE's prompt, the walking menu after a step). Ours showed the walking menu at once. The text stays up
			# under the walking menu, so this wait is a menu's (P120 B: the game speed).
			if _wait_typing(true):
				return
			_restore_pick_keep_list()
			if running_entry == 4:
				arrival_list = false    # the arrival's end draws the list again (main chat 238, NewEclDone)
			if arrival_step and running_entry == 1:
				arrival_step = false
				if party != null and arrival_pick >= 0 and arrival_pick < party.size():
					selected = arrival_pick    # NewEclDone: the member current at the arrival again, the list drawn
					selected_creature = -1
					list_lit = selected
					after_lit = -1
				arrival_pick = -1
			state = State.DONE
		"GOTO":
			_jump(a[0])
		"WAIT_KEY":
			# Death Knights (Combat Chat 210; Pools' table 0x1D, no operands): the text stays and row 24 shows the
			# game's PRESS BUTTON OR ENTER TO CONTINUE lit until a key, then the line clears (DOSBox, lab combat208/dlab,
			# the shipped slot A's BEGIN ADVENTURING, ECL1.16's opening: combat210/cap n5.png, n6.png; Talonius' Pools
			# eclvm.pas EclContinuePrompt, read only).
			_pause_for_menu({}, [EclScript.press_text()])
		"JOURNAL_ENTRY":
			# Death Knights (Combat 214; Pools' table 0x1F, one operand; Talonius' Pools eclvm.pas EclJournalEntry, read
			# only): the text window cleared for START.EXE's "This is recorded as journal entry " (game.json
			# journal_text) with the number and a full stop, then PRESS as WAIT_KEY's. DOSBox, ECL1.36 0x8E98 after
			# SIR THOM: THIS IS RECORDED AS JOURNAL ENTRY 8. (lab combat214 o_c2); ours had said NOT BUILT YET.
			var jt := _exe_string(String(GameData.game().get("journal_text", ""))).to_upper() + str(_value(a[0]) & 0xFF) + "."
			if msg_log != null:
				msg_log.script_text(jt, true)
			text = jt
			white_from = -1
			# Pools (main chat 307; EclJournalEntry draws in colour 10, read only): green whatever 0x39 holds.
			text_colour = 10 if _print_colour() >= 0 else -1
			colour_runs = []
			print_chars += typed_chars(jt)
			typewriter = false
			text_changed = true
			_note_shown()
			_pause_for_menu({}, [EclScript.press_text()])
		"YES_NO":
			# Death Knights (Combat Chat 210; Pools' table 0x22): YES NO on row 24, YES lit (DOSBox, the same opening's
			# DO YOU WISH TO REST?: cap n7.png); the answer in choose().
			# Combat 230 (DOSBox lab combat230 f/b0, a second look a_1: Vingaard's 1,0, ECL1.33 0x9950 NO, then 0x9996
			# 'THEN LEAVE.' DO IT?): YES lit again, not the NO just taken (Talonius' Pools menucore.pas YesNoMenu sets
			# the choice to its default each time, read only).
			menu_hl = 0
			_pause_for_menu({}, ["YES", "NO"])
			_menu_kind = "yes_no"
		"CLEAR_TEXT_EXIT":
			# Death Knights (Combat Chat 210; Pools' table 0x23): the text box cleared, the view drawn again, the script
			# ended (Talonius' Pools eclvm.pas EclRedrawExit, read only). Seen (Combat 214, lab combat214 o_a4, o_a5,
			# again in ours' a4 / a5): ECL1.36 0x9446 after Ayn Rampike's figure (9C06's SPRITE_START 64): the
			# original's view drawn again without her; ours had kept the figure (picture 255: figure_kept). So a
			# figure or a picture up is taken down.
			# Combat 220 (DOSBox, lab combat220 f/C0: the hiding man, ECL1.33 0x9144-0x9431: ADD 1 to C04C, CALL 0x2DCB at
			# 12,12, PICTURE 86, ..., SUBTRACT 1 from C04C, CLEAR_TEXT_EXIT: the original draws 12,11 S, ours kept 12,12's
			# view): with a picture or figure up, UpdateEclDisplay draws the view at the party's square (Pools
			# eclmenu.pas UpdateEclDisplay, read only), so a script's move since the last redraw shows.
			# Combat 229 (DOSBox lab combat229 f/c42, a second run c52: Vingaard's 8,11, ECL1.33 0x8B52 YES, 0x8BBA writes
			# the old square into C04B / C04C, 0x8BC8 CLEAR_TEXT_EXIT: 9,11 W drawn with the room's door ahead; ours kept
			# 8,11's room): a script's move marks the view dirty (Talonius' Pools eclmenu.pas WriteGbvm, read only), so
			# the exit draws it with no picture up (rule exit_redraws_moved).
			if gfx_shown or picture_up or sprite_id >= 0 or (pos_dirty and EclScript.rule("exit_redraws_moved")) or init_mark:
				view_redrawn = true
				pos_dirty = false
				if init_mark and not place_drawn.is_empty():
					# Pools (init_mark, Combat 266): the line held since a LOOK drawn again as it stands now, the clock and
					# the travel flag's SEARCH (1 for the whole of a LOOK's script) too, until the party turns or steps.
					place_drawn = {"hide": read_byte(0x49FB), "at": [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15,
						read_byte(PARTY_DIR) & 3], "time": GameClock.text(self), "search": read_byte(0x6DCA) != 0}    # 0x6DCA: main's SEARCH_FLAG
				init_mark = false
				# Pools (rule exit_redraws_moved): the redraw clears the picture and figure flags (UpdateEclDisplay: eclPicShown,
				# monSpriteShown; Talonius' Pools eclmenu.pas, read only), so a later script's exit doesn't draw again for an old
				# figure. Main chat 321 (*seen*, pdlab g321 fA k37-k40: the Fire Giant Cave, the hill giants' figure at 10,12,
				# then the cave-in's DAMAGE and 0x8D2A CLEAR_TEXT_EXIT at 4,8: the place line stays blank; ours drew it).
				if EclScript.rule("exit_redraws_moved"):
					gfx_shown = false
				# Combat 221 (DOSBox lab combat221 f/g34: ECL2.49 0x8E1E after DAMAGE's hit lines blanked it, PICTURE 78
				# up): the redraw prints the place line again (UpdateEclDisplay's PrintMiscInfo); ours left it blank.
				place_blank = []
			# Main chat 309 (pdlab from p164b_kuto_gate, lab data/c309/pd307 kuto4 k02-k04: Sasha's SHALL WE GO NOW? at
			# 0,4 W (event 44), NO: ECL1.16 0x8B79 writes 1,4 back, 0x8B87 CLEAR_TEXT_EXIT; the next step west runs
			# Sasha's line again; ours kept 0,4's event, so the on-move's 0x8777 (event 44 facing W) ran the guard's ARE
			# YOU LEAVING PHLAN? at 1,4): Pools' UpdateEclDisplay reads the square's event at the party's x, y every time
			# (Talonius' Pools eclmenu.pas, read only; Silver's and Curse's don't). Rule exit_reads_square.
			if EclScript.rule("exit_reads_square") and square_info.is_valid():
				write_byte(SQUARE_INFO, int(square_info.call(read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15)))
			text = ""
			text_changed = true
			draw_dirty = true
			sprite_id = -1
			figure_kept = false
			if picture_up:
				picture = 255
				picture_up = false
				gfx_shown = false
			# Combat 223 (DOSBox lab combat221 f/g34: ECL2.49 0x8DE0 LOAD_CHAR DURFEY, DAMAGE, ..., 0x8E1E CLEAR_TEXT_EXIT:
			# DURFEY stays lit over the walking menu; Talonius' Pools EclRedrawExit, read only: UpdateEclDisplay draws the
			# view and the place line, not the list, then EclExit). Ours lit SIR LOIN again.
			_restore_pick_keep_list()
			state = State.DONE
		"PROGRAM":
			_restore_pick()
			program = _value(a[0])
			state = State.PROGRAM
		"LOAD_CHAR":
			var lc := _value(a[0])
			if lc & 0x80 and _dismiss and selected_member() != null and print_chars > 0 and running_entry != 2 \
					and text.strip_edges() != "":
				# Chat 113 (DOSBox, 8:13's exit with PRINCESS FATIMA): the original types its text before the next
				# instruction runs, so a member dismissed after it stays in the party list while it types (her
				# farewell, then she leaves). Ours dropped her at once. Wait the typing time, then run it again.
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			_load_char(lc)
		"WHO":
			# The prompt, then a party member is picked; the window shows them.
			# Curse (rule who_keeps_cursor; Talonius' Curse EclWho, read only; main chat 220, check 870, DOSBox: the
			# Cave of the Dracolich's casks): WHO blanks the text box but leaves the printer's row where the text before
			# it ended, so a DAMAGE after it prints its hit line there (row 20 after a three-row question), not under
			# the prompt. _who_prev keeps that text for _box_start.
			_who_prev = text if EclScript.rule("who_keeps_cursor") else ""
			if EclScript.rule("who_clears_not_found"):
				# Silver Blades (main chat 286; Talonius' Silver Blades EclWho, read only): WHO clears LOAD_CHAR's not-found
				# flag. DOSBox (ECL3.97 0x860C, the storm giants' map, after 96's Vala loop ran LOAD_CHAR past the party):
				# the member picked buys the map; ours said THAT CHARACTER IS UNABLE TO.
				_char_not_found = false
			text = _string(a[0])
			_who_text = text
			text_changed = true
			var names := []
			for m in party:
				names.append((m as PartyMember).name)
			_pause_for_menu({}, names)
			_menu_kind = "who"
		"SPELL":
			# Chat 62, GAME.OVR 0x3949: the loop's stop flag ([bp-8]) is never cleared before it, so it
			# holds what the handler before left in that stack slot. After an ON_GOTO / ON_GOSUB (Pool's
			# only SPELL, 3:14's cabinets: CAST KNOCK) that is the high byte of a jump target, never 0: the
			# loop doesn't run and SPELL answers place 1, member 0, so the first member "casts Knock"
			# whether anyone has it or not, and nobody's Knock is spent (DOSBox, three parties). With the
			# flag clear (ours assumes so after any other op: not seen) the loop reads only the first
			# member's record bytes 0x18..0x69 and counts one past him.
			var id := _value(a[0])
			var place := 1
			var who := 0
			if EclScript.rule("spell_slots_memorized"):
				# Silver Blades (main chat 277, DOSBox: the headquarters' flame sphere, 1.34 A72B: SOOTHY Q's two DISPEL
				# MAGICs, memorized slots 65 and 66, spent; no CAST WHICH SPELL?; Talonius' Silver Blades EclSpell and
				# SpecialWriteZ1, read only): each member's memorized slots 0..74 (record 0x1E..0x68) in party order; the
				# first holding the id answers its slot from 0 and party index; nobody: slot 255, the last member's index.
				# Ours took Curse's bytes 0x1F..0x83: both clerics' 46 at 0x6A, past the 75, offered a MAGE DISPEL.
				var pf := RecordMap.packed_field()
				var found := false
				place = 255
				for i in party.size():
					who = i
					var m := party[i] as PartyMember
					var d := RecordMap.from_engine(m.to_record(), m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())
					for slot in int(pf[1]) if not pf.is_empty() else 0:
						if int(pf[0]) + slot < d.size() and d[int(pf[0]) + slot] == id:
							found = true
							place = slot
							break
					if found:
						break
			elif EclScript.rule("spell_wiz_slots"):
				# Death Knights (Combat 212; GAME.OVR 0x2994, the handler of op 0x3B): each member in play (record +0xC8)
				# with a spell block, its memorized slots 0..0x49 (the .WIZ's first bytes) in party order; the first
				# holding the id exactly answers its slot and party index; nobody: slot 255, the last member's index
				# (as Talonius' Pools EclSpell, read only). DOSBox lab combat212: ECL1.36's MANY ARE IN AGONY. HELP WITH
				# HEALING? YES, WILL BAND AIDA CAST CURE LIGHT WOUNDS?; ours used Pool's first-member bytes and found none.
				var found := false
				place = 255
				for i in party.size():
					who = i
					var m := party[i] as PartyMember
					if not (m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED]):
						continue
					var b := m.memorized_game_bytes()
					# Pools (ecl.json spell_slot_count 141; Combat 288): the record's spells[0..140]
					for slot in mini(b.size(), int(EclScript.rule_value("spell_slot_count", 0x4A))):
						if int(b[slot]) == id:
							found = true
							place = slot
							break
					if found:
						break
			elif EclScript.rule("spell_searches_party"):
				# Curse (main chat 225, check 892, DOSBox: the Shrine's altar door, 4.33 A72A, DETECT TRAP: NO DETECT
				# TRAP SPELL IN PARTY, [6E7A] 5; Talonius' Curse EclSpell, read only): each member's record bytes
				# 0x1F..0x83 (slots 1-101, past the 84 memorized into the fields after them) in party order; the first
				# member holding the id answers its slot and party index. Nobody: slot 255, the last member's index
				# (as is a find in slot 101).
				var found := false
				for i in party.size():
					who = i
					var m := party[i] as PartyMember
					var d := RecordMap.from_engine(m.to_record(), m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())
					for slot in range(1, 102):
						place = slot
						if 0x1E + slot < d.size() and d[0x1E + slot] == id:
							found = true
							break
					if found:
						break
				if not found or place > 100:
					place = 255
			elif not (prev_op in ["ON_GOTO", "ON_GOSUB"]) and not party.is_empty():
				var d: PackedByteArray = (party[0] as PartyMember).to_record()
				place = 255
				for p in range(1, 0x53):
					if 0x17 + p < d.size() and d[0x17 + p] == id:
						place = p
						break
				who = 1
			_write(a[1], place)
			_write(a[2], who)
		"FIND_NPC":
			# Pools' 0x37 <name> <address> (main chat 310; only Pools' table names it): the first party member with that
			# name who is an NPC (record npc byte 128 and up) answers its place from 0, plus 0x80 when out of play (+0x10D
			# 0); none answers 255 (Talonius' Pools EclFindNpc, read only). DOSBox pdlab, Myth Drannor ECL1.66 0x8F55 from
			# the Player's p194_md_in at 13,6 (frames c310/pd307/mdw_p194_md_in k08): NACACIA BENDS TO ONE KNEE ... with
			# her PIC; ours said NOT BUILT YET.
			var want := _string(a[0])
			var place := 255
			for i in party.size():
				var m := party[i] as PartyMember
				if m.name == want and m.npc >= 0x80:
					place = i
					if m.raw.size() > 0x10D and m.raw[0x10D] == 0:
						place |= 0x80
					break
			_write(a[1], place)
		"FIND_ITEM":
			# Sets the comparison: equal if anyone carries an item of that type.
			var kind := _value(a[0])
			compare = 1
			compare_eq_only = true    # GAME.OVR 0x33B0: EQ or NE only
			for m in party:
				for it in (m as PartyMember).items:
					if it.type == kind:
						compare = 0
		"DESTROY_ITEM":
			# Curse's 0x40 (no Pool script has it): every member loses the items of the type, then each record is
			# worked out again (the cached load, movement, THAC0 and AC; Talonius' Curse EclDestroyItems, read only).
			var kind := _value(a[0])
			for m in party:
				var kept: Array[GameItem] = []
				for it in (m as PartyMember).items:
					if it.type != kind:
						kept.append(it)
				m.items = kept
				(m as PartyMember).refresh_load_word()
			party_changed = true
		"TAKE_ITEMS":
			# Pools' 0x40 (content/pools/ecl.json): every member loses the items of type (arg & 0x7F); with bit 0x80
			# only those with a plus (Talonius' Pools eclvm.pas EclDestroyItems, read only). Block 17's move script
			# takes drow chain and swords (62, 63) on the surface; block 18's passages take magic items. Ours had no
			# case: a note under the page ('YOU NOTE THE CAVE LOCATION.', main 339 `gw2` k27) and no item taken.
			var arg := _value(a[0])
			var kind := arg & 0x7F
			var magic_only := (arg & 0x80) != 0
			for m in party:
				var kept: Array[GameItem] = []
				for it in (m as PartyMember).items:
					if it.type != kind or (magic_only and it.plus == 0):
						kept.append(it)
				m.items = kept
				(m as PartyMember).refresh_load_word()
			party_changed = true
		"HAS_EFFECT":
			var m := selected_member()
			compare = 0 if m != null and m.has_affect(_value(a[0])) else 1
			compare_eq_only = false
		"PARTY_CHECK":
			_party_check(a)
		"NPC_ADD":
			if print_chars > 0 and running_entry != 2 and text.strip_edges() != "":
				# Chat 113 (DOSBox, 4:2's SKULLCRUSHER): the original types the text before NPC_ADD runs, so the
				# member joins the party list once it has typed (with the press after it); ours showed him with
				# the text's first character. Wait the typing time, then run it again (as LOAD_CHAR, NEW_ECL).
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			# The game loads the monster record as a party member (see EclVM.npc_requests).
			npc_requests.append([_value(a[0]), _value(a[1])])
			if npc_adder.is_valid():
				npc_adder.call()
			party_changed = true
		"NPC_REMOVE", "REMOVE_MEMBER":
			# Curse's 0x3E DUMP (no Pool script has it): the current member leaves whatever the NPC flag; the one
			# before becomes current (the next when it was the first) and is the one put back after the script
			# (Talonius' Curse EclDump, CharGen.RemoveCreature, read only). Death Knights' and Pools' 0x3E
			# (REMOVE_MEMBER in their ecl.json) is the same (Talonius' Pools EclDump, read only; Combat 235, DOSBox
			# Dargaard Keep's tunnel ECL3.96 0x8910: DURFEY leaves, LUNA TICK above him lit and current, combat235
			# f/jl0, jo1; ours said NOT BUILT YET and kept him).
			var m := selected_member()
			if m != null:
				party.remove_at(selected)
				selected = clampi(selected - 1, 0, maxi(party.size() - 1, 0))
				selected_creature = -1
				walk_selected = selected
				# ... and the party list is drawn again with that member lit (EclDump's DisplayParty; main chat 238,
				# DOSBox check 1167: Alias leaves, the honeysuckle text shows FAELAR lit; ours kept DURGIN).
				list_lit = selected
				party_changed = true
		"CALL":
			match EclScript.call_key(int(a[0].value)):
				0x8000, 0x8001:
					duel = int(a[0].value) - 0x7FFF
				0xC01E:
					# The party moves one square ahead (wrapping at the map edge, as the
					# original masks the coordinates).
					var d := read_byte(PARTY_DIR) & 3
					write_byte(PARTY_X, (read_byte(PARTY_X) + [0, 1, 0, -1][d]) & 0x0F)
					write_byte(PARTY_Y, (read_byte(PARTY_Y) + [-1, 0, 1, 0][d]) & 0x0F)
					# A place line a DAMAGE blanked stays blank on the new square (chat 115, DOSBox: 5:5's hedge, check
					# 121's keys: the view at 11,5, no place line until the party turns).
					if not place_blank.is_empty():
						place_blank = [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15, d]
					# ... and reads the new square's info byte and wall ahead on the map up
					# (GAME.OVR 0x8F1F, 0x8F33; chat 61).
					if wall_info.is_valid() and not on_overland:
						var nx := read_byte(PARTY_X) & 15
						var ny := read_byte(PARTY_Y) & 15
						if square_info.is_valid():
							write_byte(SQUARE_INFO, int(square_info.call(nx, ny)))
						write_byte(WALL_AHEAD, int(wall_info.call(nx, ny, d)))
				0xC018 when (not on_overland or running_entry == 4) and wall_info.is_valid():
					# In a 3D area (DS 0x49FA = 1) the original's 0xC018 reads the wall ahead
					# again (GAME.OVR 0x3AFA-0x3B12; chat 61); nothing else. An arrival runs
					# the new block's init with 0x49FA = 1 whatever the area (GAME.OVR 0x3F2E;
					# the view's kind is set after it, 0x3F4C-0x3F94), so a band's or the
					# wilderness's init reads it too: on the 3D map still in memory, at the
					# square and facing last written (chat 72, DOSBox: 1:18 0,4 W off the edge,
					# the wilderness, into 8:27's band: 1, 1:18's wall at 15,4 E; p22c2).
					write_byte(WALL_AHEAD, int(wall_info.call(read_byte(PARTY_X) & 15,
						read_byte(PARTY_Y) & 15, read_byte(PARTY_DIR) & 3)))
				0xC01B, 0xC018:
					# Read / change a wilderness square through 0x00FB, 0x00FC, 0x00B1 and
					# 0x035F. The original never does either: its ECL memory ignores writes
					# to those three addresses and has nothing behind 0x035F, so the scripts'
					# lists of blocked squares never match (checked in the lab: squares on
					# them can be walked onto). The squares the scripts mean to change are
					# changed by the wilderness view itself (OverlandMap.tile).
					pass
				0x0806:
					pass    # the wilderness view gives way to the picture frame (main does it)
				0x2C90:
					if print_chars > 0 and running_entry != 2 and text.strip_edges() != "":
						# The text before it types first, over the old view (main chat 109, DOSBox: 1:18's FLEE, THE
						# PARTY RUNS AND ESCAPES. typed in 1.0 s beside the orc at 14,5, then 9,4 W with the text
						# still up; ours moved at once). As at COMBAT and NEW_ECL: wait, then run the CALL again. The
						# view and the place line stay where they were until it runs (redraw_pending: 14,5 S while it types).
						redraw_pending = true
						pc = _at
						delay_chars = print_chars
						print_chars = 0
						typing_wait = true
						state = State.WAIT
						return
					# Redraws the view after the script moved the party, and with it the new
					# square's info byte (0xC04F), which the step script then reads for its
					# event: the Slums' booth (event 19) puts the party out at 14,12 and runs
					# the step script again, which must find 14,12's event, not the booth's
					# (ours looped there; the original doesn't).
					if square_info.is_valid():
						write_byte(SQUARE_INFO, int(square_info.call(read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15)))
					# Curse's refresh also reads the wall ahead again (content/<game>/ecl.json rules;
					# the original only when it redraws, which a script's move or turn always makes it do: check 678).
					if EclScript.rule("refresh_reads_wall_ahead") and wall_info.is_valid():
						write_byte(WALL_AHEAD, int(wall_info.call(read_byte(PARTY_X) & 15,
							read_byte(PARTY_Y) & 15, read_byte(PARTY_DIR) & 3)))
					# ... and the place line as 0x49FB is now: a script that sets it after this call (1:18's FLEE,
					# 0x9E62) still shows the square until the party turns or steps (main chat 109, DOSBox: 9,4 W
					# 10:56, then S 10:56 at the first turn; ours hid it at once). See main's _place_line.
					view_redrawn = true
					redraw_calls += 1
					draws_seen += 1
					# The original's handler (GAME.OVR 0x3A3F) redraws only with a redraw flag set (DS:0x84E0/E3/E5/E6/E8);
					# a step clears 0x84E0 after its own redraw, before the square's script (0x421E), so the step script's
					# CALL leaves a blanked place line blank (chat 115, DOSBox: 5:5's hedge, check 121's keys).
					# Curse (rule damage_sets_no_redraw): only a pending redraw (draw_dirty: a picture, a figure, the
					# party moved or turned, the sky or colours) draws it again (Talonius' Curse EclCall, read only).
					if EclScript.rule("damage_sets_no_redraw"):
						if draw_dirty and not dirty_from_damage:
							place_blank = []
					elif not step_fresh:
						place_blank = []
					# Chat 121: with the clock and the sky as drawn then (6:28's init calls this at the hour it found,
					# then sets the hour to 0, and its on-move turns 0x49FD to day; DOSBox: the escort's PRESS page
					# shows 20:56 under a black sky, ours 00:56 under cyan).
					if not place_hold or draw_dirty:
						place_drawn = {"hide": read_byte(0x49FB), "at": [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15,
							read_byte(PARTY_DIR) & 3], "time": GameClock.text(self), "sky": [read_byte(0x49FD), read_byte(0x49FE)]}
						# Silver Blades: the script's own square and facing on the line as they stand now (main chat 262,
						# DOSBox: ECL1.32's step through the door at 14,2 E moves the party, calls this with 0x4AFD at 3,
						# then adds the step: "3,15 E" until the next turn shows "4,15 N"; main.gd _place_line).
						var sc: Dictionary = GameData.game().get("status_cells", {})
						if not sc.is_empty():
							place_drawn["status"] = [read_var(String(sc["x"]).hex_to_int()),
								read_var(String(sc["y"]).hex_to_int()), read_var(String(sc["facing"]).hex_to_int())]
						place_hold = false
					if _box_blank and draw_dirty:
						# Main chat 281 (DOSBox, Silver's temple, ECL2.52's init: the party moved, CLEAR_BOX, this CALL,
						# then YOU HAVE ENTERED AN OLD TEMPLE. over the antechamber's view; Talonius' Silver Blades and
						# Curse eclvm.pas EclCall redraw the map view when the party moved or a picture, a figure or the
						# sky changed, read only): a redraw ends CLEAR_BOX's black view. Ours kept it black.
						_box_blank = false
						_box_blank_kept = false
						view_blank = false
					draw_dirty = false
					# Pools (rule exit_redraws_moved): the redraw clears the moved mark and the picture and figure flags too
					# (UpdateEclDisplay: eclPicState.dirty, eclPicShown, monSpriteShown; Talonius' Pools eclmenu.pas, read
					# only), so a later exit doesn't draw again. Main chat 321 (*seen*, pdlab g321 fA k37-k40: the Fire Giant
					# Cave's cave-in, ECL1.32 0x8C7D-0x8C99 moves the party with refreshes, then DAMAGE and 0x8D2A
					# CLEAR_TEXT_EXIT: the place line stays blank; ours drew it at the exit).
					pos_dirty = false
					init_mark = false     # Pools: the refresh's UpdateEclDisplay spends the area's mark too (see init_mark)
					if EclScript.rule("exit_redraws_moved"):
						gfx_shown = false
					dirty_from_damage = false
					dirty_kept = false
					refresh_carry = false
					ecl_gfx = false
					damage_seen = false
					# The redraw also wipes an approaching figure: City Hall's guard (3:8 0xB3D9)
					# walks up, YES to "DO YOU LEAVE?" puts the party outside and calls this;
					# ours kept drawing the guard over the street (Jeremy, 2026-11-13).
					sprite_id = -1
					# ... and a picture: the temple's "THEN YOU MUST LEAVE." (3:0 0xAA3B) puts
					# the party back a square and calls this; the original shows the 3D view
					# (the door), ours kept the priest's portrait (P44, Jeremy 2026-11-14).
					picture = 255
					# Silver Blades' refresh also clears the picture's flags when it redraws (a picture up means it
					# does), so the next figure at distance 0 draws its picture whatever the last head was (main chat
					# 263, DOSBox: the Well's DUCK, ECL1.33 8965 CALL then SPRITE_START 71, 0, 71: the priest's
					# picture with THE PRIESTS HAVE DEFEATED THE MAGES!; ours kept the view. Talonius' Silver Blades
					# eclvm.pas EclCall, read only; Curse's keeps them: check 716).
					if EclScript.rule("refresh_clears_picture"):
						picture_up = false
				0x2C4E, 0x2C51, 0xC003, 0xC009:
					# Around the bands' loops that rewrite wilderness tiles (7:26's land recovering
					# after the pyramid, 0xAD66..0xAE89 with 0xC003/0xC009 a row at a time; 8:27's
					# at 0xAB25..0xAB99). The original's CALL handler (GAME.OVR 0x3A36, value -
					# 0x7FFF) acts only on 0x2C90, 0x8000/0x8001, 0xBA03, 0xC01E and 0xC018:
					# these do nothing there (chat 24). Our wilderness view draws those squares
					# from 0x4AB3 itself (OverlandMap.tile). Before, ours printed "[not built
					# yet: call C003 ...]" in the message box after the recovery text.
					pass
				0xBA03:
					pass    # plays sound effect [0x03DE] (8 the Rolf tour's, 10 thunder); silent here
				_:
					_note("call %04X" % int(a[0].value))
		"CLOCK":
			# GAME.OVR 0x3807 (chat 64): the handler reads its operand, then fetches the value of
			# operand number [bp-1], a stack byte it never sets (what the previous handler left,
			# as SPELL's flag, chat 62), and adds that many minutes (0x241A1, unit 1 = 0x49C7).
			# Pool's only CLOCK (7:17 0x9D37, the nomads' escorted walks) always follows a GOSUB,
			# and there the slot read holds 0: no time passes (DOSBox: 13 + 5 steps, the clock
			# cells unchanged; differential check 94). Other cases keep the operand (not seen).
			# Main chat 279 (DOSBox, Silver Blades' old man, ECL1.16 0xB09C, CLOCK 6, 3: the tale's and the next pages keep
			# "2,9 W 00:19" and "06:20", the time after six hours only at the refresh CALL 0xB3C0 or the treasure's
			# screen; Talonius' Silver Blades, Curse, Pool eclvm.pas EclClock, read only: AdvanceTime, no redraw): the
			# place line keeps the time it was drawn with (place_drawn, as a held line: the refresh CALL draws it anew
			# only with a redraw pending). The square's event only: the move script runs before the walking loop's redraw.
			var shown_time := GameClock.text(self) if state == State.RUNNING and running_entry == 1 and not on_overland else ""
			if a.size() >= 2:
				# Curse's CLOCK (two operands, content/curse/ecl.json): the amount, then the clock's counter it
				# counts (1 minutes ... 4 days; Talonius' Curse eclvm.pas EclClock and AdvanceTime, read only).
				var unit := _value(a[1])
				if unit >= 0 and unit <= 6:
					minutes_passed += GameClock.advance(self, unit, _value(a[0]))
			elif prev_op != "GOSUB":
				minutes_passed += GameClock.add_minutes(self, _value(a[0]))
			if shown_time != "" and GameClock.text(self) != shown_time:
				if place_drawn.is_empty():
					place_drawn = {"hide": read_byte(0x49FB), "at": [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15,
						read_byte(PARTY_DIR) & 3], "time": shown_time}
					var sc: Dictionary = GameData.game().get("status_cells", {})
					if not sc.is_empty():
						place_drawn["status"] = [read_var(String(sc["x"]).hex_to_int()),
							read_var(String(sc["y"]).hex_to_int()), read_var(String(sc["facing"]).hex_to_int())]
					place_hold = true
				elif not place_drawn.has("time"):
					place_drawn["time"] = shown_time
		"GOSUB":
			stack.append(pc)
			_jump(a[0])
		"RETURN":
			if stack.is_empty() and EclScript.rule("return_exits"):
				# Curse: through EXIT, as EXIT above (its typing wait and the member picked put back; Talonius' Curse
				# EclReturn). The typing wait runs this RETURN again, which finds the stack still empty.
				if _wait_typing(true):
					return
				_restore_pick()
				state = State.DONE
			elif stack.is_empty():
				state = State.DONE
			else:
				pc = stack.pop_back()
		"COMPARE":
			compare_eq_only = false
			if a[0].type == 0x80 or a[1].type == 0x80 or a[0].type == 0x81 or a[1].type == 0x81:
				var s0 := _string(a[0])
				var s1 := _string(a[1])
				compare = 0 if s0 == s1 else (-1 if s0 < s1 else 1)
			else:
				compare = _value(a[0]) - _value(a[1])
		"COMPARE_AND":
			compare = 0 if (_value(a[0]) == _value(a[1]) and _value(a[2]) == _value(a[3])) else 1
			compare_eq_only = true    # GAME.OVR 0x1833: EQ or NE only
		"IF_EQ", "IF_NE", "IF_LT", "IF_GT", "IF_LE", "IF_GE":
			var passed := _test(op)
			if coverage != null:
				coverage.branch(block_key, _at, "T" if passed else "F")
			if not passed:
				var skipped := ecl._read(pc)
				if not skipped.is_empty():
					pc += int(skipped["size"])
		"ADD":
			_write(a[2], _value(a[0]) + _value(a[1]))
		"SUBTRACT":
			_write(a[2], _value(a[1]) - _value(a[0]))
		"MULTIPLY":
			_write(a[2], _value(a[0]) * _value(a[1]))
		"DIVIDE":
			var d := _value(a[1])
			_write(a[2], _value(a[0]) / d if d != 0 else 0)
			# Curse's DIVIDE leaves the remainder in 0x7F3F too (content/curse/ecl.json; Talonius' Curse eclvm.pas
			# EclArith, read only); the square's search entry picks the event's once-only bit with it (main chat 181,
			# DOSBox: the Temple of Gond's accolyte at 3,7, 14 mod 8 = 6 in the original's save).
			var rem_at := EclScript.divide_remainder()
			if rem_at >= 0:
				write_var(rem_at, _value(a[0]) % d if d != 0 else 0)
		"AND":
			var r := _value(a[0]) & _value(a[1]) & 0xFF   # a byte (GAME.OVR 0x1B6B)
			_write(a[2], r)
			# GAME.OVR 0x1B84: the flags compare 0 with the result (0x8DBE), so IF_GT is never true and IF_LT
			# is "not 0" (chat 62: 3:14's rugs test bit 4 with IF_GT; the original offers them again and again).
			compare = -r
			compare_eq_only = false
		"OR":
			var r := (_value(a[0]) | _value(a[1])) & 0xFF
			_write(a[2], r)
			compare = -r
			compare_eq_only = false
		"RANDOM":
			# GAME.OVR 0xF7A: the top is a byte, raised by one unless it is 255, then Random(n): 0..top, but
			# 0..254 for a top of 255 (3:0's tavern: RANDOM 255; ours rolled 0..255; chat 62).
			var top := _value(a[0]) & 0xFF
			_write(a[1], _script_roll(top if top < 255 else 254))
		"RANDOM0":
			var top := _value(a[1])
			_write(a[0], _script_roll(top) if top > 0 else top)
		"WRITE_MEM":
			if a[0].type == 0x80:
				_write_string(a[1], a[0].value)
			elif a[0].type == 0x81:
				# A string held in memory: copied whole ("YOU HAVE SURPRISED A PARTY OF" +
				# the monsters' name, put together this way by the random encounters).
				_write_string(a[1], _string(a[0]))
			else:
				var view_was := read_byte(VIEW_3D)
				_write(a[1], _value(a[0]))
				if view_held < 0 and int(a[1].get("value", -1)) == VIEW_3D and read_byte(VIEW_3D) != view_was \
						and CurseOverland.active():
					view_held = view_was
		"WRITE_MEM_BASE_OFF":
			_write(a[1], _value(a[0]), _value(a[2]))
		"COPY_MEM":
			# GAME.OVR 0x1BA7: the cell at the address plus a byte offset, whatever the source's type.
			_write(a[2], read_var(int(a[0].value) + (_value(a[1]) & 0xFF)))
		"PRINT":
			_who_blank_text()
			_runes_to_box = false
			if msg_log != null:
				msg_log.script_text(_print_string(a[0]), text.strip_edges() == "")
			if text == "":
				_seams = PackedInt32Array()
				text_colour = _print_colour()
				colour_runs = [[0, text_colour]] if text_colour >= 0 else []
			else:
				if _seams_text != text:
					_seams = PackedInt32Array()
				_seams.append(text.length())
				var c := _print_colour()
				if c >= 0:
					if _runs_text != text or colour_runs.is_empty():
						colour_runs = [[0, text_colour]]
					if int(colour_runs[-1][1]) != c:
						colour_runs.append([text.length(), c])
			var before := text
			text += _print_string(a[0])
			_seams_text = text
			_runs_text = text
			print_chars += typed_chars(_print_string(a[0]))
			typewriter = false
			text_changed = true
			_note_shown()
			_print_page(before)
		"PRINT_CLEAR":
			if print_chars > 0 and running_entry != 2 and text.strip_edges() != "":
				# The text printed since the script last stopped hasn't been seen: the original types it at game
				# speed x 10 ms a character before this one clears it (1:18 0xA713 "... ONLY A WAND OF FEAR!",
				# then 0xA38A's PRINT_CLEAR: up 2.2 s at speed 4 in DOSBox; ours never showed it). Wait for that,
				# then run this PRINT_CLEAR again (main chat 107).
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			_runes_to_box = false
			if msg_log != null:
				msg_log.script_text(_print_string(a[0]), true)
			text = _print_string(a[0])
			white_from = -1
			text_colour = _print_colour()
			colour_runs = []
			print_chars += typed_chars(_print_string(a[0]))
			typewriter = false
			text_changed = true
			_note_shown()
			_print_page("")
		"PRINT_RETURN":
			if _runes_to_box and runes_shown:
				rune_lines.append("")
			else:
				_who_blank_text()
				if msg_log != null:
					msg_log.script_break()
				var seamed := _seams_text == text
				var runs_kept := _runs_text == text
				text += "\n"
				if seamed:
					_seams_text = text
				if runs_kept:
					_runs_text = text
				text_changed = true
		"CLEAR_BOX":
			var box_redraws := bool(GameData.game().get("clear_box_redraws", false))
			if box_redraws and _wait_typing():
				return
			_runes_to_box = true
			view_held = -1
			if box_redraws:
				# Main chat 284 (DOSBox, Silver's ECL3.80 0x8E96: the frost giants' LEAVE and FLEE move the party,
				# CLEAR_BOX, a redraw, the script ends: the text box empty under EXIT; Talonius' Silver Blades and
				# Curse border.pas, read only: the frame's redraw clears rows 1-22, the text rows too). Ours kept
				# the giants' page. The text typed out first, as before a PRINT_CLEAR.
				if text != "":
					text = ""
					white_from = -1
					text_changed = true
				# Curse (Talonius' Curse eclvm.pas EclClearBox, read only; DOSBox, main chat 192, Yulash's SNEAK IN): the
				# frame, the party list and the place line redrawn, the view black inside its frame (a picture up keeps
				# its first frame) until an op redraws the view or the script stops. Pool's CLEAR_BOX as before.
				_box_blank = true
				view_blank = true
				# Main chat 281 (DOSBox, Silver's save G: ECL1.32 97FB CLEAR_BOX after PICTURE 113, the mineshaft, then
				# NEW_ECL 48: the frame, the party list and the place line over the view's black; Talonius' Silver
				# Blades and Curse eclvm.pas EclClearBox draw the frame over whatever is up, read only): a full-screen
				# picture ends here. Ours kept it across the top.
				box_ends_big = true
				box_line = "%s %s" % ["NESW"[read_byte(PARTY_DIR) & 3], GameClock.text(self)]
				if read_byte(0x49FB) == 0:
					box_line = "%d,%d %s" % [read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15, box_line]
				var shown := String(place_text.call()) if place_text.is_valid() else ""
				if shown != "":
					box_line = "%s %s" % [shown, GameClock.text(self)]
				if place_hold:
					place_drawn = {}    # the place line redrawn as 0x49FB now stands (main chat 206)
					place_hold = false
				# ... the roster drawn on the current member (DisplayParty(curChar); main chat 197, DOSBox: the travel's
				# LOAD_CHAR walk, ECL1 0xB2EB, leaves the last member loaded, and Essembra's CLEAR_BOX lights FAELAR;
				# check 732).
				if selected >= 0:
					list_lit = selected
			elif bool(GameData.game().get("clear_box_blanks_view", false)):
				# Pools (Combat 277, *seen*: the Descent's Traned, ECL1.35 0x9214, NPC_ADD then CLEAR_BOX with no CALL
				# after it: the view window black through THE CAPTIVES SLOWLY RECOVER, journal 77 and the walking menu,
				# drawn again after VIEW and back, lab combat277 o_trn2 k35 / k41 / k46; Talonius' Pools eclvm.pas
				# EclClearBox draws the frame, the party and the misc line, EclExit no view, read only): the view stays
				# black past the script's end until a redraw (a view op, a CALL with something dirty, a turn or step,
				# a screen over it: end_kept_blank). Ours drew the view at once.
				_box_blank = true
				_box_blank_kept = true
				view_blank = true
		"SPRITE_START":
			if _wait_typing():
				return
			# A figure walks up: sprite id, starting distance, the portrait it ends on.
			# Pools (ecl.json rule "sprite_3d_only"; Talonius' Pools eclmenu.pas DisplayMonster, read only): no figure
			# for sprite 255 and the picture only in the 3D view; with the view off, nothing drawn (Death Knights,
			# Combat Chat 210, DOSBox: ECL1.16's THE BATTLE IS JOINED. over PICTURE 112, cap/b9).
			# Combat 225: the fourth operand, the foes' ways, is set before the figure (Talonius' Pools eclvm.pas
			# EclSetupMonster, read only).
			if a.size() > 3 and EclScript.rule("hostile_directions"):
				hostile_dirs = _value(a[3])
			if EclScript.rule("sprite_3d_only") and read_byte(VIEW_3D) == 0:
				write_byte(approach_max_at(), _value(a[1]))
				return
			sprite_id = _value(a[0])
			sprite_started = true
			sprite_starts += 1
			gfx_shown = true
			ecl_gfx = true
			draw_dirty = true
			dirty_from_damage = false
			figure_kept = false
			encounter_max = _value(a[1])
			encounter_advances = 0
			write_byte(approach_max_at(), encounter_max)
			write_byte(approach_at(), mini(int(open_ahead.call()) if open_ahead.is_valid() else 2, encounter_max))
			# GAME.OVR 0x10FA: the figure is drawn at that distance (0x6DC1: the given one, nearer with a wall
			# in the way), and SPRITE_ADVANCE counts it down (0x155D); ours drew it at the given one, so with a
			# wall one square nearer it took one ADVANCE more to become the picture (chat 63).
			sprite_distance = read_byte(approach_at())
			sprite_picture = _value(a[2])
			sprite_head = _picture_head_cell()
			sprite_hidden = picture_up and sprite_distance > 0
			# Combat 232 (Death Knights; ecl.json picture_blocks_monster; Talonius' Pools eclvm.pas ShowPicture and
			# eclmenu.pas DisplayMonster, read only: PICTURE n sets the monster's picture flag, and while it is set the
			# figure and its picture aren't drawn at all, at any distance, until PICTURE 255, the refresh CALL, a fight or
			# the script's end clear it). DOSBox lab combat232 f/h8: ECL2.50 0x8B07 PICTURE 5 (SPARK), LEAVE with
			# [4C81] 1, then 0x8DC0 SPRITE_START 255, 0, 1, 0 and A SILENT WARRIOR SKELETON ... over SPARK's picture;
			# ours drew the skeleton. The barracks' same START after a step (0x900A, f/r3) draws it.
			if _mon_flags_clear and sprite_id != 255 and EclScript.rule("picture_blocks_monster"):
				# Main chat 326 (Pools, *seen*: pdlab, the Web's ramparts 1,4, ECL1.83 0x95EA SPRITE_START 255, 2, 38 (the
				# drow), the page through NEW_ECL 85 and back, HELP HER? YES, 0x9603 SPRITE_START 5, 2, 255: the spider walks
				# up over the redrawn view; ours kept the drow): with the flags cleared by a NEW_ECL the figure draws as with
				# no picture (DisplayMonster redraws the view first; Talonius' Pools eclmenu.pas, read only): a picture still
				# drawn from before the NEW_ECL (the init's run starts with picture_up false) is taken down.
				picture_up = false
				sprite_hidden = false
				picture = 255
			_mon_flags_clear = false
			if picture_up and EclScript.rule("picture_blocks_monster"):
				sprite_hidden = true
				if sprite_id == 255:
					sprite_id = -1
				return
			# A figure that starts at distance 0 is the picture at once: START (GAME.OVR 0x1188) and ADVANCE
			# (0x158C) draw through the same routine with the distance, and at 0 it draws the picture (P102,
			# main chat 107, DOSBox: 2:15's mad man, START 15, 0, 25, shows picture 25 with his text; ours drew
			# figure 15's nearest frame until a DELAY ended, so IGNORE flashed the picture up).
			if sprite_distance == 0:
				_arrived()
			elif sprite_id == 255 and EclScript.rule("sprite_255_picture_at_once") and sprite_picture != 255 and not on_overland:
				# Combat 221 (Death Knights; Talonius' Pools eclmenu.pas DisplayMonster, read only: the picture when the
				# distance is 0 or the sprite is 255; DOSBox lab combat221, the tower's crypts, ECL2.48 0x8CEE START 255,
				# 2, 1, 0 and 0x8DB4 START 255, 1, 1, 15, 0x9036 255, 2, 1, 0: picture 1 with the text, f/i14, j14, m16;
				# ours drew the corridor). Sprite 255 has no figure to bring nearer: the picture at once, the distance kept.
				figure_kept = false
				figure_head_shown = sprite_head
				picture = sprite_picture
				picture_head = sprite_head
				sprite_id = -1
				picture_up = true
		"SPRITE_ADVANCE":
			if _wait_typing():
				return
			encounter_advances += 1
			# The original's APPROACH shows the figure again only when it comes nearer (Talonius' Curse eclvm.pas
			# EclApproach, read only): at distance 0 already it does nothing (check 909: the first owl bear room's
			# figure starts at 0 against a wall and stays its START head portrait).
			var approached := read_byte(approach_at()) > 0
			if approached:
				write_byte(approach_at(), read_byte(approach_at()) - 1)
			sprite_distance = read_byte(approach_at())
			sprite_hidden = picture_up and sprite_distance > 0
			# Main chat 226 (Combat 131's check 908, the Wizard's Tower's owl bears, ECL5.51 B06B: WRITE_MEM 49, [6DE1],
			# SPRITE_START 49, 2, 49, WRITE_MEM 255, [6DE1], two ADVANCEs): DisplayMonster reads the head cell when
			# it runs, so the figure that reaches the party here is a plain PIC if the cell is 255 now, whatever it
			# was at the START (Talonius' Curse and Pool v1.3 eclmenu.pas DisplayMonster, read only). Ours kept
			# START's head (a HEAD/BODY portrait).
			if approached:
				sprite_head = _picture_head_cell()
			# Reaching the party it becomes their picture at once (chat 40, DOSBox: the Slums'
			# orcs, 2:20 0x9E22 START at 1, ADVANCE, PRINT: the orc's picture with the text and
			# under A BATTLE BEGINS...; ours drew the nearest figure frame, then the corridor).
			if sprite_distance == 0:
				# Curse's PIC NOT FOUND (main chat 226, check 908; Talonius' Curse portrait.pas LoadAnimation, read
				# only): a plain PIC (head 255) not on the current disk prints the line, waits for a key and draws
				# nothing, so the figure stays (main.gd _pic_not_found).
				if approached and sprite_id >= 0 and sprite_head == 255 and not on_overland and EclScript.rule("pic_own_disk") \
						and not _picture_none() and pic_missing.is_valid() \
						and bool(pic_missing.call(sprite_picture)):
					figure_kept = true
					pic_pause = true
					state = State.WAIT
					delay_chars = 0
				elif picture_up and EclScript.rule("picture_blocks_monster"):
					sprite_hidden = true      # Combat 232: the picture flag still set, nothing drawn (see SPRITE_START)
				else:
					_arrived()
		"SPRITE_OFF":
			if _wait_typing():
				return
			sprite_id = -1
			gfx_shown = false
		"CLEAR_MON":
			# GAME.OVR 0x1FA3: the creature count (0x4435) back to 0, the coin pile (0x67F4) and the item
			# pile (0x6810) emptied: a TREASURE before CLEAR_MON is gone (no Pool script has one; chat 63).
			sprite_id = -1
			monsters = []
			monster_teams = []
			monster_morale = []
			monsters_loaded = 0
			treasure = []
			treasure_items = []
			PartyMember.colours_drawn.clear()
		"DELAY":
			state = State.WAIT
			delay_chars = print_chars
			print_chars = 0
		"PICTURE":
			# Pools (ecl.json rule picture_keeps_view; Combat 266, *seen*: pdlab from main 340's H_rb1, the road's
			# caravan, ECL1.17 0xAA9F: VIEW_3D 1, CLEAR_BOX, VIEW_3D 0, PICTURE 145; c266rb1 k05: the framed screen with
			# the party list and the merchant under THEY SET UP A TEMPORARY STOCKADE., k07 the same with the shop's
			# menu; Talonius' Pools eclvm.pas ShowPicture, read only: below 240 the picture goes in the view window of
			# the screen that is up): such a picture keeps the screen CLEAR_BOX drew. Ours went back to the overland.
			var pic_op := _value(a[0])
			if not (EclScript.rule("picture_keeps_view") and pic_op < 240):
				view_held = -1
			if print_chars > 0 and running_entry != 2 and text.strip_edges() != "":
				# Chat 113 (DOSBox, 2:20's patrol, PAY: THEY PAW THROUGH YOUR COINS AND LEAVE. types over the kobold,
				# then PICTURE 255 brings the view back with the text up): the old picture stays while the text types.
				# Ours changed it with the text's first character. Wait the typing time, then run it again.
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			picture = _value(a[0])
			picture_head = _picture_head_cell()
			_mon_flags_clear = false
			if CurseOverland.is_big(picture):
				# Main chat 231 (Talonius' Curse eclvm.pas EclPicture, portrait.pas DisplayBigPic, read only; DOSBox,
				# check 993: the Standing Stones' TYRANTHRAXUS, PICTURE 123): a full-screen picture redraws the window
				# frame, clearing the text box; ours kept the text, under no picture.
				text = ""
				text_changed = true
			if picture == 255 and (gfx_shown or sprite_id >= 0) and read_byte(VIEW_3D) != 0 \
					and square_info.is_valid():
				# Main chat 244 (DOSBox, check 1236: ECL6.64's Princess Daemir, PICTURE 72, then FLEE moves the party
				# back to 13,13 and PICTURE 255 redraws the view; the save has 13,13's byte, 0, and 13,14's wall
				# ahead; Talonius' Curse DisplayMapView, read only, reads the square's event byte again in a 3D
				# area): a PICTURE 255 that redraws reads the square's byte where the party stands now. With no
				# picture up it draws nothing and the byte stays (check 744's red web).
				write_byte(SQUARE_INFO, int(square_info.call(read_byte(PARTY_X) & 15, read_byte(PARTY_Y) & 15)))
			picture_up = picture != 255
			gfx_shown = picture != 255
			if picture != 255 and picture_head == 255 and picture < 120 and picture != pic_loaded \
					and GameData.game().get("pic_load_blanks_bottom", false):
				# Curse (game.json pic_load_blanks_bottom): loading a PIC animation (no head, below 120, not the one already
				# loaded) blanks row 24, so the walking menu a step left there (row24_left) goes until a menu draws there
				# (Talonius' Curse portrait.pas LoadAnimation, read only: "Loading...Please Wait" while animations are on,
				# then spaces; DOSBox, main chats 245 and 246: 6.64's elfish spirit, row 24 empty while its text types,
				# lab data/c245/p176/o2; 2.4's PICTURE 13 after the Fire Knives, data/c246/p188/e0-e2). Ours kept the menu.
				row24_left = ""
			if picture != 255 and GameData.game().get("picture_drops_keys", false):
				if picture_head != 255 or picture >= 120 or picture != pic_loaded:
					keys_dropped = true
				if picture_head == 255:
					pic_loaded = picture if picture < 120 else -1
			if picture == 255:
				write_byte(PICTURE_HEAD, 255)
		"MENU_HORIZONTAL":
			var items := []
			for i in range(2, a.size()):
				items.append(_string(a[i]))
			# GAME.OVR 0x1E5A: a menu of one choice reading exactly this is shown as the
			# game's own prompt (the other press-return wordings stay as the script has them).
			# The wording is the game's (content/<game>/ecl.json press_text; main chat 181, DOSBox: Curse's 7,7 narrow street
			# shows PRESS <ENTER>/<RETURN> TO CONTINUE for its script's PRESS BUTTON OR RETURN TO CONTINUE.).
			if items.size() == 1 and items[0] == EclScript.press_text():
				items[0] = PRESS_TO_CONTINUE
			# Silver Blades lights a script menu's first word whatever the last menu left lit (game.json
			# menus.script_menu_first; main chat 263, DOSBox twice at Marcus' door, save F: after NO and STAY taken
			# by their letters, LEAVE STAY opened on LEAVE and DO YOU LEAVE? on YES; ours kept the letter's word, as
			# Pool and Curse do. Talonius' Silver Blades eclvm.pas EclHMenu, read only).
			if bool(GameData.game().get("menus", {}).get("script_menu_first", false)):
				menu_hl = 0
			_pause_for_menu(a[0], items)
		"MENU_HORIZONTAL_BOX":
			# Death Knights' 0x31 (Combat 213; Talonius' Pools of Darkness eclvm.pas EclHMenu, read only): the game's
			# own question added to the text window (START.EXE's length-prefixed string at game.json menu_box_prompt,
			# "what do you do"), then a script menu as MENU_HORIZONTAL with its first word lit. DOSBox: ECL1.36 0x91CC,
			# the outpost's bar: NOW WHAT DO YOU DO above TALK DRINK LEAVE, TALK lit (lab combat213 o_r3.png).
			var box_q := _exe_string(String(GameData.game().get("menu_box_prompt", ""))).to_upper()
			# Main chat 309 (Pools, *seen*: pdlab, Taydome's Keep's giants, ECL1.22 0x80F8, lab c309/pd307 thar k07): the
			# question is drawn in colour 10 after a speaker's yellow words (EclHMenu's DisplayMessageWindow, read only).
			if box_q != "" and _print_colour() >= 0:
				if text == "":
					colour_runs = [[0, 10]]
				else:
					if _runs_text != text or colour_runs.is_empty():
						colour_runs = [[0, text_colour]]
					if int(colour_runs[-1][1]) != 10:
						colour_runs.append([text.length(), 10])
				if text == "":
					text_colour = 10
			if text != "" and box_q != "":
				# Main chat 326 (Pools, *seen*: pdlab, the Web's stockade 1,9, ECL1.83 0x8C36 "STORM SAYS. " filling its row):
				# the question is a string of its own (EclHMenu's DisplayMessageWindow, read only), so the last PRINT's
				# trailing space is never skipped at the new row and the question starts at column 1 there (a seam).
				if _seams_text != text:
					_seams = PackedInt32Array()
				_seams.append(text.length())
			elif text == "":
				_seams = PackedInt32Array()
			text += box_q
			_seams_text = text
			_runs_text = text
			text_changed = true
			var items := []
			for i in range(2, a.size()):
				items.append(_string(a[i]))
			menu_hl = 0
			_pause_for_menu(a[0], items)
		"MENU_VERTICAL":
			var title := _string(a[1])
			if _title_keep == null and typewriter and running_entry != 2 and typed_chars(title) > 0:
				# Chat 118: with the typewriter on, the title types before the items show (see typewriter).
				_title_keep = text
				text = title
				text_changed = true
				pc = _at
				delay_chars = typed_chars(title)
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			if _title_keep != null:
				text = _title_keep
				_title_keep = null
			var items := []
			for i in range(3, a.size()):
				items.append(_string(a[i]))
			var left := row24_left
			_pause_for_menu(a[0], items)
			# Chat 118 (DOSBox, 5:3's gate from check 24's start): a vertical menu leaves row 24 alone, the walking menu a
			# step left there too; it stays after the choice while the next texts type (AN ALARM ..., A VOLLEY OF
			# BOULDERS ...; WHAT PASSWORD DO YOU GIVE?) until DAMAGE's prompt or the input clears it.
			row24_left = left
			menu_vertical = true
			menu_question = _string(a[1])
		"ON_GOTO", "ON_GOSUB":
			var index := _value(a[0])
			var inside := index >= 0 and index < _value(a[1]) and index + 2 < a.size()
			if coverage != null:
				coverage.branch(block_key, _at, str(index) if inside else "out")
			if inside:
				if op == "ON_GOSUB":
					stack.append(pc)
				_jump(a[index + 2])
		"NEW_ECL":
			view_held = -1
			if print_chars > 0 and running_entry != 2 and text.strip_edges() != "":
				# As at COMBAT (main chat 108): the original types the text printed since the script last stopped
				# before the next instruction runs (START.EXE 0x7782), so it is up for its typing time before the
				# new block loads and its init prints over it (main chat 109: 5:5's YOU GO UPSTAIRS. before NEW_ECL
				# 7, 6:28's YOU ESCAPE FROM THE OUTPOST., 8:13's princess; six sites). Wait, then run it again.
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			place_back_at_rest = not place_blank.is_empty()   # kept blank into the new area (chat 117)
			row24_left = ""
			new_ecl = _value(a[0])
			if prev_op == "CLEAR_BOX" and bool(GameData.game().get("clear_box_redraws", false)):
				box_line_kept = box_line
			elif not (running_entry == 4 and box_line_kept != ""):
				# Main chat 281 (DOSBox, Silver's save G: CLEAR_BOX, NEW_ECL 48, whose init goes on with NEW_ECL 51; the
				# line stays "44,36 E 18:24" at 51's page and walking menu, 50,50 N at the first turn): a NEW_ECL from the
				# init of a block entered with the line kept keeps it (Talonius' Silver Blades eclvm.pas NewEclDone runs
				# the inits in turn with no redraw between, read only).
				box_line_kept = ""
			state = State.NEW_ECL
			# Combat Chat 28, GAME.OVR 0x404E: entering the new block clears the script-pick flag (0x4430), so
			# a LOAD_CHAR before NEW_ECL is never undone: the member it left stays selected (8:13's DO YOU
			# WANT TO LEAVE looks for PRINCESS FATIMA with LOAD_CHAR 0..7 and leaves the last member lit; the
			# original's camp at 8:27 opens on DORN, seen in DOSBox from p22c3's s16c).
			_script_pick = false
			_mon_flags_clear = true
		"LOAD_AREA_MAP":
			area_map = [_value(a[0]), _value(a[1]), _value(a[2])]
			# The original keeps the loaded map's id at 0x49C5 (lab, chat 10: save F in New
			# Phlan has 0, save J from the Slums 20); scripts test it (the Wealthy Area's
			# 31 is the Temple of Bane's map, 1:24 0x993D, 0x99C7).
			# 4,4,0 / 5,5,0 / 6,6,0: the wilderness, one of its three bands; a map of
			# its own (mode 0 or 2) means a 3D area. The wilderness leaves 0x49C5 as it was
			# (lab, chat 20: into 6:25 from the Slums the original kept 20; ours wrote 4).
			var band: bool = area_map[0] == area_map[1] and area_map[0] >= 4 and area_map[0] <= 6 and area_map[2] == 0
			if area_map[0] < 127 and not band:
				write_byte(AREA_MAP_ID, area_map[0])
			if band:
				overland_band = area_map[0] - 4
				on_overland = true
			elif area_map[0] < 127 and area_map[1] in [0, 2]:
				on_overland = false
			# Mode 16 turns the view into a page for PRINT_RUNES; mode 2 brings the view back.
			if area_map[1] == 2 and runes_shown:
				runes_closing = true
			_arrival_load(1)
		"LOAD_AREA_DECO":
			area_deco = [_value(a[0]), _value(a[1]), _value(a[2])]
			_arrival_load(2)
		"LOAD_FILES":
			# Death Knights (Combat Chat 210; 0x21): a map below 127 loads while the 3D view's cell is set (the loaded
			# map's id at 0x4BC5, the engine's 0x49C5: the saves' C 36, I 48, J 98). Combat 212 (GAME.OVR 0x15C7, the
			# handler 0x21 shares with 0x37): three operands, only the first read for 0x21 (not 255 or 127, with
			# 0x4BE6 set); the walls are 0x37's (LOAD_WALLS, ecl.json). With two, ECL1.36's init lost its walk.
			var m := _value(a[0])
			if m < 127 and read_byte(VIEW_3D) != 0:
				area_map = [m, 0, 0]
				write_byte(AREA_MAP_ID, m)
				on_overland = false
				mark_loaded_map(m)
			if EclScript.rule("load_files_walls") and a.size() > 1:
				# Pools (main chat 306; Talonius' Pools eclvm.pas EclLoadFiles, read only): the second operand is the wall
				# set, 255 keeps the loaded one.
				var pws := _value(a[1])
				if pws != 255:
					wall_set = pws
			_arrival_load(3)
		"LOAD_WALLS":
			# Death Knights' 0x37 (Combat 212; GAME.OVR 0x164C-0x1717, 0x21's handler): with 0x4BE7 and 0x4BE8 set
			# (every area init sets them first) the first operand goes to slot 0 (DS:0xC078, the save's 0xA08) unless
			# it is 255 (slot emptied) or 127; ours keeps that one set. Each area's init passes its own (ECL1.32 2,
			# ECL1.36 1, ECL2.49 3, ECL3.98 7: slots C 1 and J 7 agree). Not built: the third operand to slot 3,
			# and with either flag clear the three to slots 1-3 (no DKK script seen to need them).
			var ws := _value(a[0])
			if read_byte(VIEW_3D + 1) != 0 and read_byte(VIEW_3D + 2) != 0 and ws != 255 and ws != 127:
				wall_set = ws
		"SURPRISE":
			# As the original: a d6 for each side against (d + 2 - a) and (b + 2 - c); the
			# monsters' surprise wins when both come up (names from ssi-engine: the result
			# is COMBAT_IS_AMBUSH; rules as documented by Pilgrim's reconstruction).
			var party_roll := _ri(1, 6)
			var mon_roll := _ri(1, 6)
			var result := 0
			if party_roll <= _value(a[3]) + 2 - _value(a[0]):
				result = 1
			if mon_roll <= _value(a[1]) + 2 - _value(a[2]):
				result = 2
			write_byte(AMBUSH, result)
		"COMBAT":
			if print_chars > 0 and running_entry != 2 and text.strip_edges() != "" \
					and (read_byte(TEMPLE_FLAG) == 1 or read_byte(SHOP_FLAG) == 1 \
					or not monsters.is_empty() or not treasure.is_empty() or duel == 1):
				# The original types a script's text before the next instruction runs (START.EXE 0x7782, game
				# speed x 10 ms a character), so a text PRINTed just before a fight, a treasure, a shop or a
				# temple is up while it types; ours went to that screen at once and the text was never seen
				# (4:10 0xACBC, the knight's gifts: 4.5 s at speed 4 in DOSBox, then THE PARTY HAS FOUND
				# TREASURE!). Wait as at a PRINT_CLEAR (main chat 108), then run this COMBAT again.
				pc = _at
				delay_chars = print_chars
				print_chars = 0
				typing_wait = true
				state = State.WAIT
				return
			# The fight brings the place line back, not the COMBAT before its text has typed (chat 116, DOSBox
			# 8:13's truce kobold, REFUSE: the roof's DAMAGE, then BEFORE YOU RECOVER, KOBOLDS ARRIVE. types with
			# the place line still blank; ours showed it again during the text).
			place_blank = []
			row24_left = ""       # the fight's screen redraws row 24
			# Silver Blades' first arm (game.json vault cell; main chat 255, Talonius' Silver Blades eclvm.pas EclCombat,
			# read only): with no monsters and no duel, the vault cell set opens the vault (cleared first).
			var vc := String(GameData.game().get("vault", {}).get("cell", "")).hex_to_int() if String(GameData.game().get("vault", {}).get("cell", "")) != "" else -1
			if vc >= 0 and monsters.is_empty() and duel == 0 and read_byte(vc) == 1:
				write_byte(vc, 0)
				state = State.VAULT
			elif read_byte(TEMPLE_FLAG) == 1:
				state = State.TEMPLE
			elif read_byte(SHOP_FLAG) == 1:
				# Shops reuse the after-combat treasure screen: pause and let the caller
				# open the shop with the TREASURE item list.
				state = State.SHOP
			elif not monsters.is_empty() or not treasure.is_empty() or duel == 1:
				# A fight (the arena's needs no monsters: CALL 0x8000 makes the opponent), or with treasure only a treasure find: pause while the caller
				# runs it (experience and treasure screens), then end_combat().
				state = State.COMBAT
				# Chat 17: a fight starts with 0x6E33 ("an ally was attacked") clear (GAME.OVR 0xE492).
				write_byte(ALLY_ATTACKED, 0)
				# Main chat 167: and the encounter's morale over 100 is cut to 100 in the same step (Talonius' Pool v1.3,
				# the fight's setup beside the line above; the bank sweep, checks 445 and 493: 5:3's and 5:4's patrols' 101).
				if read_byte(MORALE_BASE) > 100:
					write_byte(MORALE_BASE, 100)
			else:
				_note("combat")
				write_byte(COMBAT_RESULT, 0)
				_clear_fight_mods()
				_post_combat_rules(0)    # Pools runs PostCombat with nothing loaded too (eclvm.pas EclCombat)
		"ENCOUNTER_MENU":
			typewriter = false      # GAME.OVR 0x32E0, at the menu's end
			_enc = {"dest": a[3], "reactions": [], "texts": [],
				"flee_need": _value(a[12]), "mon_speed": _value(a[13])}
			for i in range(4, 9):
				_enc.reactions.append(_value(a[i]))
			for i in range(9, 12):
				_enc.texts.append(_string(a[i]))
			var ahead := 2
			if open_ahead.is_valid():
				ahead = int(open_ahead.call())
			encounter_max = _value(a[1])
			# A new approach (GAME.OVR 0x2C80-0x2D6C: +0x580 = argument 2, +0x582 = the open
			# squares ahead capped by it): an earlier SPRITE_START's advances don't count (Combat
			# Chat 20, p13b5: 2:20's kobolds after the goblins' SPRITE_ADVANCE stood 1 square too near).
			encounter_advances = 0
			encounter_distance = mini(ahead, encounter_max)
			write_byte(approach_max_at(), encounter_max)
			write_byte(approach_at(), encounter_distance)
			# The monsters' figure stands at that distance (it becomes their picture
			# when they reach the party).
			sprite_id = _value(a[0])
			sprite_started = true
			gfx_shown = true
			ecl_gfx = true
			draw_dirty = true
			dirty_from_damage = false
			sprite_picture = _value(a[2])
			sprite_head = _picture_head_cell()
			sprite_distance = encounter_distance
			sprite_hidden = picture_up and sprite_distance > 0
			_arrived(true)
			_show_encounter_menu()
		"SHOP":
			_shop_by_table(_value(a[0]) if not a.is_empty() else 1)
		"TREASURE":
			if EclScript.rule("treasure_item_ids"):
				_treasure_by_ids(a)
			else:
				treasure = []
				for i in a.size():
					treasure.append(_value(a[i]))
				# GAME.OVR 0x26F5: a list of 128+ is made at once from the dice (list - 128 items).
				treasure_items = []
				if treasure.size() >= 8 and treasure[7] >= 128 and treasure[7] != 255 and treasure_maker != null and treasure_maker.ok:
					treasure_items = treasure_maker.make(treasure[7] - 128, _ri)

		"LOAD_MON":
			# GAME.OVR 0x1196: at most 63 creatures since the last CLEAR_MON (0x4435), a count of 0 loads 1;
			# with 63 loaded already it does nothing (Pool's fights stay under 57: 7:17 loads 56 - n).
			# Pools (ecl.json rule load_mon_first_below 48; Combat 247, Talonius' Pools eclvm.pas EclLoadMonster, read
			# only): the first copy only below 48 loaded, its clones to 63.
			if monsters_loaded < int(EclScript.rule_value("load_mon_first_below", 63)):
				var n := mini(maxi(_value(a[1]), 1), 63 - monsters_loaded)
				monsters_loaded += n
				monsters.append([_value(a[0]), n, _value(a[2])])
				# Silver Blades' difficulty level at the load (game.json difficulty cell; main chat 256, Talonius' Silver
				# Blades eclvm.pas EclLoadMonster, read only): the row's fourth value; the fight scales a hostile
				# monster's hit points by (level + 2) div 4 when it is 0-4.
				var dc := String(GameData.game().get("difficulty", {}).get("cell", ""))
				if dc != "":
					# Champions' cell holds 1-5 (difficulty.base 1; main chat 269, research 2 in DOSBox: NOVICE's goblins
					# at half, CHAMPION's baaz at 6/4); the row carries 0-4.
					monsters[-1].append(read_var(dc.hex_to_int()) - CampScreen.difficulty_base())
				PartyMember.draw_colours(_value(a[0]))   # the record loads now in the original
				for i in n:
					if monster_teams.size() < 63:
						monster_teams.append(0)
						monster_morale.append(-1)
		"DAMAGE":
			# Chat 114: the hit lines and the HP column change once the text before has typed (DOSBox: 8:13's
			# rocks, KOBOLDS APPEAR AND BOMBARD YOU WITH ROCKS. types with the HP as they were).
			if _wait_typing():
				return
			_damage(a)
		"GIVE_EXP":
			if EclScript.rule("award_experience"):
				_award_experience(a)
			else:
				_note("experience")
		"ROB":
			_rob(a)
		"PARLAY":
			_parlay_values = []
			for i in 5:
				_parlay_values.append(_value(a[i]))
			_pause_for_menu(a[5], ["HAUGHTY", "SLY", "NICE", "MEEK", "ABUSIVE"])
			_menu_kind = "parlay"
		"PARTY_STRENGTH":
			_write(a[0], party_strength())
		"PARTY_SKILL_CHECK":
			# As the original: the first flag says a ranger is in the party (harder to
			# surprise); the second is always 0.
			var ranger := 0
			for m in party:
				if (m as PartyMember).class_id == 4 or (m as PartyMember).class_id == 10:
					ranger = 1
			_write(a[0], ranger)
			_write(a[1], 0)
		"INPUT_NUMBER", "INPUT_STRING":
			row24_left = ""
			input_max = maxi(_value(a[0]), 1)
			if op == "INPUT_NUMBER":
				input_max = 6      # chat 122 (DOSBox, 2:20's PAY, INPUT_NUMBER 2): six digits, whatever the operand
			if op == "INPUT_STRING":
				# Chat 122 (DOSBox, 7:23's password, INPUT_STRING 6): the original takes 39 characters, row 24's width,
				# whatever the operand (ABCDEFGH stays ABCDEFGH; NOKNOKX is not NOKNOK). Ours cut at the operand.
				input_max = 39
			input_numeric = op == "INPUT_NUMBER"
			_input_dest = a[1]
			state = State.INPUT
		"PRINT_RUNES":
			if EclScript.rule("protection_wheel"):
				# Curse's 0x3C is the code wheel (rule protection_wheel): no question (as Pool's wheel), its dice only.
				for n in [26, 22, 3, 6]:
					_ri(0, n - 1)
			else:
				# Rune text where the cursor is (see RUNE_BASE): two codes to a rune, not typed (no print_chars).
				var runes := ""
				for ch in _string(a[0]):
					runes += char(RUNE_BASE + ch.unicode_at(0))
				if _runes_to_box:
					if not runes_shown:
						rune_lines = [""]
						runes_shown = true
						view_blank = false
					rune_lines[-1] += runes
				else:
					text += runes
					text_changed = true
		_:
			_note("unhandled " + op)


func _test(op: String) -> bool:
	match op:
		"IF_EQ": return compare == 0
		"IF_NE": return compare != 0
		"IF_LT": return compare < 0 and not compare_eq_only
		"IF_GT": return compare > 0 and not compare_eq_only
		"IF_LE": return compare <= 0 and not compare_eq_only
		"IF_GE": return compare >= 0 and not compare_eq_only
	return false


# --- Encounters -------------------------------------------------------------------------
# ENCOUNTER_MENU as the original does it (rules as documented by Pilgrim's reconstruction):
# operands: sprite, maximum distance, picture, where to store the outcome, five reaction
# types (one for each choice: COMBAT, WAIT, FLEE, ADVANCE, PARLAY), three texts (by
# distance 0, 1, 2), the party movement needed to flee, and the monsters' speed.
# The menu offers COMBAT WAIT FLEE PARLAY when the monsters are close (distance 0) and
# COMBAT WAIT FLEE ADVANCE otherwise. Outcomes stored: 0 the monsters flee, 1 a fight,
# 2 the party gets away, 3 talk (the script goes on to PARLAY).
#   reaction 0: FLEE gets away if the party's slowest is at least the needed movement,
#               anything else is a fight
#   reaction 1: COMBAT fights; WAIT: "BOTH SIDES WAIT."; FLEE gets away; ADVANCE comes a
#               square closer; PARLAY closes in, then talks
#   reaction 2: the monsters flee ("THE MONSTERS FLEE."), unless COMBAT and the party's
#               fastest is at least their speed (then a fight; Talonius' Curse EclEncounterMenu)
#   reaction 3: COMBAT fights; WAIT/ADVANCE close in ("BOTH SIDES WAIT." when there);
#               FLEE gets away; PARLAY closes in, then talks
#   reaction 4: COMBAT fights; FLEE gets away; anything else closes in, then talks

func _show_encounter_menu() -> void:
	var texts: Array = _enc.texts
	var i := clampi(encounter_distance, 0, 2)
	var line := ""
	for k in 3:
		var t: String = texts[(i + k) % 3]
		if t != "":
			line = t
			break
	if line != "":
		if msg_log != null and line != text:
			msg_log.script_line(line)
		text = line
		text_changed = true
	var last := "ADVANCE" if advance_offered() else "PARLAY"
	_pause_for_menu({}, ["COMBAT", "WAIT", "FLEE", last])
	_menu_kind = "encounter"


## The party's slowest and fastest (GAME.OVR 0x9484, called at ENCOUNTER_MENU's start): each figure's
## movement (+0x11C), doubled as a byte under Haste (effect 39), else halved under Slow (effect 42).
func _party_moves() -> Vector2i:
	var lo := 255
	var hi := 0
	for m in party:
		var mv := (m as PartyMember).cached_move()     # the record's cached movement (main chat 164)
		if (m as PartyMember).has_affect(39):
			mv = (mv << 1) & 0xFF
		elif (m as PartyMember).has_affect(42):
			mv >>= 1
		lo = mini(lo, mv)
		hi = maxi(hi, mv)
	return Vector2i(lo, hi)


func _close_in() -> bool:
	if encounter_distance > 0:
		encounter_distance -= 1
		encounter_advances += 1
		write_byte(approach_at(), encounter_distance)
		sprite_distance = encounter_distance
		sprite_hidden = picture_up and sprite_distance > 0
		_arrived(true)
		return true
	return false


## Monsters at distance 0 show their picture, not the nearest figure frame: P31, Jeremy's
## capture of the original (New Phlan 14,5 S: "YOU ARE BEING APPROACHED BY SOME ANGRY
## GOBLINS." with no ADVANCE, a wall ahead, the goblin's picture in the view). As an
## approaching figure's arrival at the end of a DELAY (main), and a SPRITE_ADVANCE to 0 (chat 40).
func _arrived(in_menu := false) -> void:
	# P235 (main chat 270; Talonius' Silver Blades eclmenu.pas, the figure's routine, read only): picture 255 loads no PIC
	# at all, so the figure stays at the party's square (DOSBox, save G in the ruins, ECL1.32's MONSTERS band, A3AB
	# WRITE_MEM 255, [4A0E] then SPRITE_START [4A0F], [6E7A], [4A0E]: MONSTERS ATTACK! over the figure; ours printed
	# PIC NOT FOUND). Pool's and Curse's routines have no such test (ecl.json picture_255_figure).
	if _picture_none() and sprite_id >= 0 and not on_overland:
		figure_kept = true
		return
	# Main chat 194 (DOSBox, check 717: Myth Drannor's thri-kreen, WAIT, then INSECTS WATCH YOU at distance 0): in
	# Curse a figure the encounter menu brings to the party stays a figure, its close-up picture never drawn
	# (Talonius' Curse eclmenu.pas DisplayMonster, read only: the menu's flag with a switch nothing sets).
	figure_kept = false
	if in_menu and EclScript.rule("encounter_figure_no_picture"):
		figure_kept = sprite_id >= 0 and encounter_distance == 0
		return
	# P151 (main chat 160, DOSBox at 7:26 16,26 S): on the wilderness map the figure stays a figure at the party's
	# square (main's _overland_view); no picture comes up (the bands' ENCOUNTER_MENU has picture 0 and distance 0:
	# ours showed PIC 0, the same scaly warrior for every wilderness encounter).
	if sprite_id >= 0 and encounter_distance == 0 and not on_overland:
		# Main chat 194 (DOSBox, check 716: Yulash's guards lead the party to the waiting room, the view redrawn at
		# each step, then SPRITE_START 16, 0, 16 under head 16 again: the original shows the room, ours the guard).
		# Curse draws a figure's picture only when no picture is up or the head differs from the one the last figure
		# drew (Talonius' Curse eclmenu.pas DisplayMonster, read only).
		if picture_up and figure_head_shown == sprite_head and EclScript.rule("figure_same_head_not_redrawn"):
			sprite_id = -1
			return
		figure_head_shown = sprite_head
		picture = sprite_picture
		picture_head = sprite_head
		sprite_id = -1
		picture_up = true


func _picture_none() -> bool:
	return sprite_picture == 255 and EclScript.rule("picture_255_figure")


## Resolves a choice; returns false when the menu should be shown again.
## ADVANCE is offered only at a distance and while 0x49E6 is set (GAME.OVR 0x2EC1-0x2EEF: the
## wilderness bands clear it while their wilderness view is up, and their menus show PARLAY at any
## distance; picked there, PARLAY closes in as ADVANCE would, 0x306C, until the distance is 0).
func advance_offered() -> bool:
	return encounter_distance > 0 and read_byte(VIEW_3D) != 0


func _encounter_choice(choice: int) -> bool:
	if choice == 3 and not advance_offered():
		choice = 4       # PARLAY sits where ADVANCE would be (GAME.OVR 0x2F28-0x2F46)
	var reaction: int = _enc.reactions[choice] if choice < _enc.reactions.size() else 0
	var moves := _party_moves()
	var outcome := -1
	var both_wait := false
	match reaction:
		0:
			outcome = 2 if choice == 2 and moves.x >= int(_enc.flee_need) else 1
		1:
			match choice:
				0: outcome = 1
				1: both_wait = true
				2: outcome = 2
				3:
					if not _close_in():
						both_wait = true
				4:
					if not _close_in():
						outcome = 3
		2:
			if choice == 0 and int(_enc.mon_speed) <= moves.y:
				outcome = 1
			else:
				outcome = 0
				_say("THE MONSTERS FLEE.")
				# P211 (main chat 263; Talonius' Curse eclvm.pas EclEncounterMenu, read only: the menu turns the
				# typing delay on and the line types in the text window): the line has its typing time, so the
				# script's next PRINT_CLEAR or EXIT waits for it (6.64's Red Plume, COMBAT at a distance: 9ACF's
				# PRINT_CLEAR "" wiped it at once in ours).
				_carry_chars = typed_chars("THE MONSTERS FLEE.")
		3:
			match choice:
				0: outcome = 1
				1, 3:
					if not _close_in():
						both_wait = true
				2: outcome = 2
				4:
					if not _close_in():
						outcome = 3
		4:
			match choice:
				0: outcome = 1
				2: outcome = 2
				_:
					if not _close_in():
						outcome = 3
	if outcome < 0:
		if both_wait:
			_say("BOTH SIDES WAIT.")
			# The original prints BOTH SIDES WAIT. (GAME.OVR 0x2D8D's loop), then the menu's text again at
			# once: at speed 4 it is up for about 0.2 s while it types (DOSBox, P106). Ours prints at once, so
			# it holds the line for one script delay (as a DELAY) before the menu comes back.
			_enc_waited = true
			state = State.WAIT
			return false
		_show_encounter_menu()
		return false
	_write(_enc.dest, outcome)
	_enc = {}
	return true


## Records the PRINT running now if main watches its text (watch_texts).
func _note_shown() -> void:
	if watch_texts.is_empty():
		return
	var key := "%s %04X" % [block_key, _at + EclScript.BASE]
	if watch_texts.has(key):
		shown_texts[key] = true


func _say(line: String) -> void:
	if msg_log != null:
		msg_log.script_line(line)
	text = line
	text_changed = true


## PARTY_STRENGTH as the original works it out: for each character, (cleric levels x 4 +
## HP + 5 per point of AC below 0 + 5 per point of THAC0 below 21 + magic-user levels x 8)
## / 10, added up.
## GAME.OVR 0x200C: per member (current HP + 5 x AC below 0 + 5 x (21 - THAC0) + 8 x MU level + 4 x cleric
## level) / 10, from the record's cached AC and THAC0 (+0x111, +0x110), every figure in the list; the sum is
## a byte, so it wraps past 255 (chat 62; ours capped it: no Pool party comes near).
func party_strength() -> int:
	var total := 0
	for p in party:
		var m: PartyMember = p
		var cleric: int = m.raw[0x96] if m.raw.size() > 0x9B else 0
		var mage: int = m.raw[0x9B] if m.raw.size() > 0x9B else 0
		var ac_bonus := maxi(m.cached_ac_60() - 60, 0)          # the record's cache (main chat 82)
		var hit_bonus := maxi(m.cached_thac0_60() - 39, 0)
		total += (cleric * 4 + m.hp + ac_bonus * 5 + hit_bonus * 5 + mage * 8) / 10
	return total & 0xFF


func _pause_for_menu(dest: Dictionary, items: Array) -> void:
	# One item is a "press to continue" prompt; its choice (0) is stored like any other (main chat 166).
	_menu_dest = dest
	_menu_kind = ""
	row24_left = ""
	menu_vertical = false
	menu_question = ""
	_menu_at = _at
	menu = items
	state = State.MENU


## Dev (chat 18, coverage runs): called at a script's RANDOM with (instruction offset, top); a
## value 0..top is used as the roll, -1 rolls as usual.
var dev_dice_hook := Callable()


## A script's RANDOM: 0..top, or what a coverage run's dice hook gives.
func _script_roll(top: int) -> int:
	if dev_dice_hook.is_valid():
		var v: int = dev_dice_hook.call(_at, top)
		if v >= 0 and v <= top:
			return v
	return _ri(0, top)


## The script's dice: Godot's generator, or the original's own in a lab comparison (TpDice).
func _ri(lo: int, hi: int) -> int:
	return TpDice.between(lo, hi, "ecl") if TpDice.on else _rng.randi_range(lo, hi)
