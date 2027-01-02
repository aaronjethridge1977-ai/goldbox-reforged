extends Control
## M1/M2 data browser.
##   Tab          : pictures -> maps -> walk -> pictures
##   Pictures     : Left/Right picture, Up/Down file
##   Maps         : Left/Right map, Enter to walk the map
##   Walk         : Up forward, Down back, Left/Right turn,
##                  O slot outlines, C capture (PNG + slot report to captures/), G go to "x y dir",
##                  E encamp (rest), F4 write the area's event script listing to captures/, N day/night,
##                  1-9 choose a menu item, Enter continue,
##                  V party character sheets, M monster sheets (every MONnCHA block),
##                  B test battle here (battlefield and placement; the area's set battles, PgUp/PgDn)
## Starts on the title screen.

enum Mode { PICTURES, MAPS, WALK }

@onready var _picture: TextureRect = $Picture
@onready var _map_view: MapView = $MapView
@onready var _status: Label = $Status

var _game_path := ""
var _mode := Mode.PICTURES
var _pictures: Array = []   # [{file, id, pic}]
var _maps: Array = []       # [{file, id, map}]
var _area_text := {}        # block id -> first event text in that area's ECL block
var _pic_index := 0
var _map_index := 0

# Walk mode state
var _dungeon := DungeonView.new()
var _walls: WallSet
var _walls_for := -1        # map index the wall set was built for
var _pos := Vector2i(8, 8)
var _facing := DungeonView.Dir.NORTH
var _goto: LineEdit
var _typed: LineEdit         # INPUT_STRING / INPUT_NUMBER: what the player types
var _deco := []             # current area's wall set ids, from its event script

# Event scripts
var _vm := EclVM.new()      # one VM for the session, so game flags persist between areas
var _vm_map := -1           # map index whose script is loaded
var _vm_file := 0           # ECL file number of the loaded script
var _vm_block := -1         # ECL block id of the loaded script
var _pending_move := -1     # direction of a move waiting on an on-move menu
var _by_new_ecl := false    # the area change under way comes from a script's NEW_ECL
var _arrive_by_script := false   # ... kept for _init_and_arrive (main chat 238: the list during the init)
var _event_image: Image     # picture shown in the view by an event (null = 3D view)
var _message: Label
var _dax_cache := {}

# Timed playback: script DELAYs and script-driven walks
const WALK_STEP_SECONDS := 0.22
var _timer: Timer
var _busy := false                  # a delay or walk is playing; input waits
var _hold_started := 0               # P156: Time.get_ticks_msec() when a script text's timed hold began
## P90 (chat 105, DOSBox 2:20 5,9 at speed 9): a key typed while a script prints or waits on the walking screen
## isn't lost: the original acts on the last one once the script is done ("Y L" looks, "L Y" does nothing).
var _type_ahead: InputEventKey = null
var _type_ahead_ext := false        # the first key typed since the last hand-off was an extended one (chat 127)
## Chat 128 (DOSBox at the lab's reference speed, cycles 15000; game speed 0, 4 and 9 alike): after a turn or a step the
## original redraws the view before its get-key reads again (~0.16 s a turn, ~0.3 s a step), and the get-key's drain
## merges the keys typed meanwhile (chat 127's burst rule). So a held arrow turns about every 0.16 s and walks about every
## 0.3 s, whatever the keyboard's repeat rate, and Up, Left, Right typed within a step leave the party facing right of
## where it started (3:0 14,7 W: 13,7 N). Ours acted on every key and repeat. The walking screen now holds keys (repeats
## too) for the redraw's time and hands on the burst after it. Ticks; --fast shortens it as it does every pause.
var _redraw_until := 0
var _redraw_gen := 0
var _keys_replay := false    # a --keys replay key by key (not timed=): no hold (each key waits for the last anyway)
const REDRAW_TURN_MS := 160
const REDRAW_STEP_MS := 300
## Curse (Combat Chat 124, DOSBox at cycles 15000, Tilverton's street, c210/tilv; lab combat124/burst.py): a step takes
## ~0.03 s and a turn ~0.025 s before the next key is read (Up every 0.04 s: 4 of 4 steps; every 0.02 s: 3 of 4, 0.01 s:
## 2 of 4; Left every 0.02 s: gaps 0.021-0.028 s). Its sound call doesn't wait as Pool's does (Talonius' Curse
## explore.pas, read only). game.json "walk_hold_ms" {"step", "turn"}; Pool's are the constants above.
static func _walk_hold(kind: String, pool_ms: int) -> int:
	return int(GameData.game().get("walk_hold_ms", {}).get(kind, pool_ms))
var _walk_path: Array[Vector2i] = []
var _walk_final_dir := 0
var _held_message := ""
## The original's 0x49F9 (chat 54): whether the last walking menu was the wilderness's. Its walking
## input (GAME.OVR 0x17054) ends with 0x49F9 = 0x49FA (0x173E7); on the wilderness branch (0x17285) a
## previous mode under 2 (a 3D area; 1 at start-up, 0xE9BE) loads the ICONs and redraws the whole
## screen (START.EXE 0xBA:0x2B5E), so the first wilderness menu after leaving a 3D area or loading
## shows an empty box: the jump's arrival text in 6:25, IGNORE CAVE after 6:19's LEAVE (chat 53).
var _menu_was_wild := false
## A Curse overland load's wall-set words from its save's tail (ids, then slots), saved again until a script loads wall
## sets (main chat 191); [] otherwise.
var _overland_tail := []
## Main chat 199 (check 744, DOSBox: the glen's red web, RETREAT): a square's script that moves the party leaves the
## square's byte (0xC04F) as it was; the original reads it again only on a step (and after the on-move script's move).
var _square_kept := false
var _load_deco := false       # a 3D load: the walls are the running script's own until a script loads some (main chat 199)
## A Curse overland load whose init is still running (it waits at its menus): NEW_ECLs from it keep the per-visit cells
## (_enter_script; main chat 191).
var _load_chain := false
## Curse: no 3D map in memory since an overland load (the original's map buffer is empty): a square's byte reads 0
## (NewEclDone's GetMapEvent; DOSBox, check 705: 0x3205 0 after a journey). Cleared when a 3D map loads.
var _no_map := false
## The script blocks the original runs in its wilderness modes (0x49FA 2-4: GAME.OVR 0x3F4C, from the
## block number 0x84DC); every other block, 6:19's cave among them, is mode 1 (3D) though ours shows
## some of them over the band.
const WILD_MODE_BLOCKS := [25, 26, 27]
## The fight's wilderness band field by Pool's band blocks above; another game's in game.json "wild_mode_blocks" (the
## walking screen's uses too, main 343; combat lane, Combat 263: Pools has none,
## its block 26 is Mulmaster, whose arena the original builds as a dungeon field: DOSBox pdlab c263ara, the arena's
## terrain 23 floor with the map's walls, bank 0's inDungeon [0022] 1; Talonius' Pools combatst.pas LoadCombatTileSet,
## read only: the field by inDungeon alone; ours drew Pool's wilderness band field there).
func _wild_blocks() -> Array:
	return GameData.game().get("wild_mode_blocks", WILD_MODE_BLOCKS)
var _sprite_cache := {}             # "file:id" -> frames
var _jump_next := false             # the next script move is a placement, not a walk

# The party (the game's saved party A, CHRDATA1-6) and the shop overlay
var _party: Array[PartyMember] = []
var _shop: ShopScreen
var _sheet: CharacterSheet
var _treasure: TreasureScreen
var _camp: CampScreen
var _temple: TempleScreen
var _party_menu: PartyMenu
const SEARCH_FLAG := 0x6DCA       # 1 while searching (SEARCH, LOOK); the scripts test it
var _searching := false
## Silver Blades' move mode (main chat 254; _walk_menu_words): set by MOVE, cleared by its EXIT and a loaded game (the game
## loop zeroes it once, before its walking loop; a NEW_ECL, a fight and a script's menu keep it: Talonius' Silver Blades
## eclvm.pas GameLoop, EclCombat, read only).
var _move_mode := false
var _kov_from := Vector2i(-1, -1)   # Champions' overland: the square a step left, while its on-move runs (main chat 269)
var _door_options := ""            # the LOCKED. menu while it is open ("BPKE" letters offered)
var _door_side := -1
var _door_rng := RandomNumberGenerator.new()
## Lab (chat 19): set by a coverage run. Every generator a screen seeds from the clock when it opens
## (fights, camp, shops, temples, the party menu and sheet, doors) is reseeded from this one, so a
## run's seed= replays everything, not only the script's dice.
var dev_rng: RandomNumberGenerator = null


func _dev_reseed(gens: Array) -> void:
	if dev_rng == null:
		return
	for r in gens:
		r.seed = dev_rng.randi()
const REST_PERIOD := 0x6DD2       # set by the area's "on rest" script: steps between checks
const REST_PERCENT := 0x6DD3      # ... and the chance (d100) that rest is interrupted
var _fight_treasure := []        # the event's TREASURE operands, kept for after the fight
var _fight_made: Array[GameItem] = []   # the items its list 128+ made at the TREASURE
var _combat: CombatScreen
var _types: ItemTypes

# The original's adventure screen (F12 switches to the developer view and back).
var _screen: GameScreen
var _dev_view := false
## The walking screen's test keys (Player 17's request, chat 50): N the clock, O the wall slots, B a test fight,
## Shift+M the monsters' sheet, F4 the script dump, F9 a capture, F12 the developer view, G go to (and "ending"),
## Tab the picture and map viewer. None is the original's; they answer only in lab runs: --lab or GBR_LAB=1, or a
## debug build started from the command line (every lab launcher and check), never in a release build and never in
## a game the editor runs (its debugger is attached: Jeremy plays there, and a stray N moved his clock; the Lead,
## 2026-12-08 13:09). --player-keys turns them off in a lab run too (the lab's key sweep).
static var lab_keys := "--lab" in OS.get_cmdline_user_args() or OS.get_environment("GBR_LAB") == "1" \
		or (OS.is_debug_build() and not EngineDebugger.is_active()
			and not "--player-keys" in OS.get_cmdline_user_args())
const LAB_KEYS := [KEY_N, KEY_O, KEY_B, KEY_F4, KEY_F9, KEY_F12, KEY_G]
var _view_img: Image
var _arrival_held: Image = null    # the old area's view while a Curse arrival's init waits (main chat 194)
var _arrival_calls := 0             # EclVM.redraw_calls when it was kept
var _area_view := false            # AREA: the overhead map in the view window
var _area_on_at := []               # [EclVM.redraw_calls, _map_index] when AREA last turned the map on (_status_cells)
var _automap: Automap               # QoL: mini-map (M) and full map (F) of visited squares


var _quest_log: QuestLog
var _quest_screen: QuestScreen       # combat lane: the quest log's screen (C11-4), made at the first Q
var _msg_log := MessageLog.new()     # P58 (QoL): every script text and fight line, kept with the save
var _msg_screen: MessageScreen       # its screen, made at the first H
var _settings_screen: GameSettings   # P178: SETTINGS in the game (with the Conveniences), made at the first Esc or K


## The quest tracker's view of the game now (QuestLog.evaluate with the offers shown), for its
## screen (Combat's lane, after Q7's order).
func quest_view() -> Array[Dictionary]:
	if _quest_log == null:
		return []
	return _quest_log.evaluate(Callable(_vm, "read_byte"), _vm.shown_texts)


func _ready() -> void:
	DisplayMode.apply(get_tree())          # full screen if chosen (side lane, scripts/ui/display_mode.gd)
	GameRecorder.attach(get_tree())        # RECORD MY GAME's listener (off unless SETTINGS turns it on)
	_vm.place_text = _clear_box_place      # CLEAR_BOX's place line in a game with status cells (main chat 281)
	# The quest tracker's offers that set no flag: the VM records them when shown (Q11, chat 39).
	_quest_log = QuestLog.load_file()
	for k in _quest_log.shown_keys():
		_vm.watch_texts[k] = true
	# The build's version in the window title (application/config/version), so a tester can tell builds apart.
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	if version != "":
		get_window().title = "%s %s" % [ProjectSettings.get_setting("application/config/name"), version]
	_goto = LineEdit.new()
	_goto.placeholder_text = "x y facing (e.g. 12 6 S), Enter to go, Esc to cancel"
	_goto.visible = false
	_goto.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_goto.offset_left = -210
	_goto.offset_right = 210
	_goto.offset_top = 8
	_goto.text_submitted.connect(_on_goto)
	_goto.focus_exited.connect(_on_goto_closed)
	_goto.gui_input.connect(_on_goto_input)
	add_child(_goto)
	_typed = LineEdit.new()
	_typed.visible = false
	_typed.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_typed.offset_left = -160
	_typed.offset_right = 160
	_typed.offset_top = -40
	_typed.offset_bottom = -8
	_typed.text_submitted.connect(_on_typed)
	# The box itself sits under the game screen; what's typed is drawn on row 24 (P53).
	_typed.text_changed.connect(func(_t: String) -> void: _show())
	# Chat 123 (DOSBox, 2:20's PAY): Escape ends a typed answer as Enter does ("56" Esc paid 56, "1A" Esc and Esc at an
	# empty field asked again); Godot's LineEdit only stopped editing on it (the keys after it lost, the next Enter
	# only took the field back).
	# Chat 129 (DOSBox, the same wager): the field takes only what the original's reader does (_input_char); the
	# LineEdit's own editing keys (the caret, Delete, select all, paste, undo) never reach it.
	_typed.gui_input.connect(func(ev: InputEvent) -> void:
		if not ev is InputEventKey:
			return
		_typed.accept_event()
		if not ev.is_pressed():
			return
		var c := _input_char(ev as InputEventKey)
		if c == INPUT_END:
			_on_typed(_typed.text)
		elif c == INPUT_BACK:
			_typed.text = _typed.text.left(-1)
			_show()
		elif c >= 32 and (_typed.max_length <= 0 or _typed.text.length() < _typed.max_length):
			_typed.text += String.chr(c)
			_show()
		_typed.caret_column = _typed.text.length())
	add_child(_typed)
	_screen = GameScreen.new()
	_screen.visible = false
	add_child(_screen)
	_message = Label.new()
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_message.add_theme_font_size_override("font_size", 18)
	_message.anchor_left = 0.0
	_message.anchor_right = 0.5
	_message.anchor_top = 1.0
	_message.anchor_bottom = 1.0
	_message.offset_left = 16
	_message.offset_right = -8
	_message.offset_top = -230
	_message.offset_bottom = -64
	_message.visible = false
	add_child(_message)
	GameClock.set_time(_vm, 0, 0)   # a new game starts at 00:00
	_shop = ShopScreen.new()
	_shop.visible = false
	_shop.closed.connect(_on_shop_closed)
	add_child(_shop)
	_sheet = CharacterSheet.new()
	_sheet.visible = false
	_sheet.closed.connect(_on_walk_view_closed)
	add_child(_sheet)
	_shop.sheet = _sheet
	_vm.square_info = _script_square_info
	_vm.wall_info = _script_wall
	_treasure = TreasureScreen.new()
	_treasure.visible = false
	_treasure.closed.connect(_on_treasure_closed)
	add_child(_treasure)
	_camp = CampScreen.new()
	_camp.visible = false
	_camp.closed.connect(_on_camp_closed)
	_camp.save_requested.connect(_camp_save)
	_camp.time_passed.connect(_on_camp_rested)
	_camp.interrupted.connect(_on_rest_interrupted)
	_camp.start_memorized.connect(_begin_adventure)
	add_child(_camp)
	_party_menu = PartyMenu.new()
	_party_menu.visible = false
	_party_menu.closed.connect(_on_party_menu_closed)
	_party_menu.save_requested.connect(_save_original)
	_party_menu.load_requested.connect(_on_party_menu_load)
	_party_menu.level_up_done.connect(_on_level_up_done)
	add_child(_party_menu)
	_temple = TempleScreen.new()
	_temple.visible = false
	_temple.closed.connect(_on_temple_closed)
	add_child(_temple)
	_combat = CombatScreen.new()
	_combat.visible = false
	_combat.finished.connect(_on_event_fight_finished)
	# Chat 17: "ATTACK ALLY" answered YES: 0x6E33 = 1, which 7:17's nomads read after the fight
	# ("THE FILTHY TRAITORS!"). GAME.OVR 0x151F4.
	_combat.ally_attacked.connect(func(): _vm.write_byte(EclVM.ALLY_ATTACKED, 1))
	add_child(_combat)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)
	_automap = Automap.new()
	_automap.set_anchors_preset(Control.PRESET_FULL_RECT)
	_automap.gate = func() -> bool:
		_automap.party_rows = _party.size()     # Combat: the mini-map stays below the party list
		# not over the lost fight's page (Combat 218: DKK's EVIL ATTACKS wipe, the mini-map's box stayed over THE MONSTERS REJOICE)
		return _screen.visible and _mode == Mode.WALK and not _lost and not _vm.on_overland and not _off_3d() and _big_pic() < 0 and not (_shop.visible \
			or _sheet.visible or _combat.visible or _treasure.visible or _camp.visible \
			or _temple.visible or _party_menu.visible or (_start_menu != null and _start_menu.visible) \
			or (_ending != null and _ending.visible))
	# P232 (Combat 179): the automap's stitched areas (game.json automap_stitch) read the zone cell and the place line's
	# cells; `settled`: only while no script runs (else -1).
	_automap.read_cell = func(addr: int, settled: bool) -> int:
		if settled and (_busy or not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]):
			return -1
		return _vm.read_var(addr)
	add_child(_automap)
	_game_path = GameData.find_game_path()
	if _game_path == "":
		# Ask for the player's own copy (GameFolderScreen), then start over with it.
		_status.text = ""
		var ask := GameFolderScreen.new()
		ask.ready_to_start.connect(func(_p: String) -> void: get_tree().reload_current_scene())
		add_child(ask)
		return
	# The copy this game reads, in the log for reports (GameCopy; ABOUT shows it too): hashed on
	# a thread of its own, the line logged when it's done (Lead, 2026-11-17: not on the start's path).
	print("Game folder: ", _game_path)
	GameCopy.start(_game_path)
	_types = ItemTypes.load_file(_game_path)
	GameScreen.load_art(_game_path)
	DungeonView.vga_palette = PackedByteArray()   # Pools' view palette (main chat 306) is set again by its wall set
	# Silver Blades keeps its text font in 8X8D5.DAX, block 201 as before (Talonius' Silver Blades textrend.pas
	# LoadGameFont, read only; its 8X8D1 has no 201): content/<game>/game.json "font_file" (main chat 253).
	var font_file := String(GameData.game().get("font_file", ""))
	if font_file != "":
		var fd := DaxFile.open(_game_path.path_join(font_file))
		if fd != null and fd.blocks.has(201):
			GameScreen._font = fd.blocks[201]
	# The game speed the program starts with (content/<game>/game.json "start_speed"; Curse's 4, Pool's 1 as CampScreen
	# has it: Talonius' Curse gameinit.pas InitializeGame, read only; main chat 170 saw GAME SPEED = 4).
	CampScreen.speed = int(GameData.game().get("start_speed", CampScreen.speed))
	CharacterSheet.types = _types
	CharacterSheet.spells = SpellTable.shared(_game_path)
	CharacterSheet.game_path = _game_path
	GameItem.names_path = _game_path   # P221
	GameItem.plus_fixes = GameData.game().get("item_plus_fixes", [])   # P227
	var keep_cfg: Dictionary = GameData.game().get("appraise", {}).get("keep_item", {})
	GameItem.keep_heal = keep_cfg if bool(keep_cfg.get("heal_old", false)) else {}   # P257
	for i in range(1, 7):
		var m := PartyMember.load_files(_game_path.path_join("CHRDATA%d.SAV" % i), _game_path.path_join("CHRDATA%d.ITM" % i))
		if m != null:
			m.recalculate(_types)
			_party.append(m)
	_vm.party = _party
	_vm.npc_adder = _add_npcs     # NPC_ADD joins at once (EclVM.npc_adder; Combat Chat 138)
	_vm.open_ahead = _open_ahead
	_vm.pic_missing = _pic_not_found
	_vm.msg_log = _msg_log
	_msg_log.where = _log_where
	_vm.tables = ClassTables.shared(_game_path)
	_vm.overland = OverlandMap.shared(_game_path)
	_vm.treasure_maker = TreasureMaker.shared(_game_path)
	var battle_only := false
	for arg in OS.get_cmdline_user_args():
		battle_only = battle_only or arg.begins_with("--battle=")
		# --seed=<n>: the same dice every run (for the lab's step-by-step comparisons and the push gate's
		# differential checks). Chat 31: every generator that rolls, as the bot's _seed_all does (the script's
		# dice, the screens', the doors, Godot's global); it used to seed only the global one, so the script's
		# dice stayed on the clock (check 4's bugbear: the toll or "THEY ARE IMPOSTERS!" at random).
		if arg.begins_with("--seed="):
			_seed_all(int(arg.get_slice("=", 1)))
		# --fast: the lab's long tours run every pause and fight step 25 times faster.
		if arg == "--fast":
			Engine.time_scale = 25.0
			# Headless runs sleep 6.9 ms a frame (low-processor mode): about 145 frames a second,
			# which held every lab run to 10% of a core. --fast lifts it (chat 16).
			if not "--frame-sleep" in OS.get_cmdline_user_args():
				OS.low_processor_usage_mode = false
				OS.low_processor_usage_mode_sleep_usec = 0
		# --time-scale=<n> (lab, after --fast): game timers run n times faster still (chat 17:
		# the bot's quiet window is counted in game time, so 1000 makes it a few frames).
		if arg.begins_with("--time-scale=") and OS.is_debug_build():
			Engine.time_scale = float(arg.get_slice("=", 1))
		if arg == "--no-draw" and OS.is_debug_build():
			dev_no_draw = true
		# --coverage=<file>: record which parts of the event scripts run (M6). Dev builds only.
		if arg.begins_with("--coverage=") and OS.is_debug_build():
			_vm.coverage = ScriptCoverage.new(arg.trim_prefix("--coverage="))
		# --branches=<file>: at each script menu, also try every choice in a copy of the VM (M6).
		if arg.begins_with("--branches=") and OS.is_debug_build():
			_shadow = ShadowExplorer.new(arg.trim_prefix("--branches="))
	for file_name in GameData.list_files(_game_path, "DAX"):
		if battle_only and not file_name.begins_with("GEO"):
			continue
		var dax := DaxFile.open(_game_path.path_join(file_name))
		if dax == null:
			continue
		for id in dax.ids():
			var block: PackedByteArray = dax.blocks[id]
			if file_name.begins_with("ECL"):
				var strings := GoldBoxText.find_strings(block)
				if not strings.is_empty():
					_area_text[id] = strings[0].text
				continue
			if file_name.begins_with("GEO"):
				var m := GeoMap.decode(block)
				if m != null:
					_maps.append({"file": file_name, "id": id, "map": m, "block": block})
				continue
			var animated := file_name.begins_with("PIC") or file_name.begins_with("SPRIT") or file_name.begins_with("FINAL")
			var pic := EgaPicture.decode_any(block) if animated else EgaPicture.decode(block)
			if pic != null:
				_pictures.append({"file": file_name, "id": id, "pic": pic})
	# Start on the main title screen (TITLE.DAX block 2).
	for i in _pictures.size():
		if _pictures[i].file == "TITLE.DAX" and _pictures[i].id == 2:
			_pic_index = i
	# Testing aid for the lab: --battle=GEO2.DAX:20:13:7:W:2:4:6:4:2 (map file, map id, x, y,
	# facing, monster file, monster id, count, picture, distance or -1, then optionally more
	# monster rows as id,count,picture) [--battle-image=path]
	# prints where everyone starts and saves the battlefield, then quits. With
	# --battle-fight=<seed> it also fights it out (computer on both sides), printing every roll;
	# --battle-fight=<seed>:away replays the free-attack check (see CombatScreen.run_fight);
	# --battle-morale=<n> sets the encounter's morale (the scripts use 99 or 60);
	# --battle-strong gives the party 200 HP, AC -10 and THAC0 1.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--battle="):
			_battle_check(arg.trim_prefix("--battle="))
			return
	# Lab: --play=<plan file> plays the game from a plan (PlayBot), from the start menu on.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--play="):
			_keys_replay = true    # chat 128: the bot waits for each key; no redraw hold
			var bot := PlayBot.new()
			bot.main = self
			add_child(bot)
			bot.run.call_deferred(arg.trim_prefix("--play="))
			return
	# F3 from a screen or an event (P56): the scene was started afresh to load the quick save.
	if _reload_quick:
		_reload_quick = false
		_on_start_chosen("continue", "")
		if not _replay_left.is_empty():
			_replay_keys.call_deferred(_replay_left)   # lab: a --keys replay carries on
		return
	# Testing aid: with --keys=, start straight in the last quick save and replay.
	var keys_arg := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--keys="):
			keys_arg = arg.trim_prefix("--keys=")
	if keys_arg != "" and FileAccess.file_exists(_save_path()):
		_quick_load()
		_replay_keys.call_deferred(keys_arg.split(","))
		return
	# Otherwise the title and the start menu.
	_start_menu = StartMenu.new()
	add_child(_start_menu)
	_start_menu.chosen.connect(_on_start_chosen)
	SaveListScreen.quick_path = _save_path()     # the save/load list (Combat lane, QoL 5)
	_start_menu.open(_game_path, FileAccess.file_exists(_save_path()))


var _start_menu: StartMenu


func _on_start_chosen(what: String, letter: String) -> void:
	_automap.enabled = Automap.load_enabled()
	match what:
		"continue":
			_quick_load()
		"load":
			load_original_save(letter)
		"new":
			_automap.from_save({})
			_msg_log.clear()
			_new_game()
		"create":
			_automap.from_save({})
			_msg_log.clear()
			# As the original starts: an empty party, the party menu's CREATE / ADD, then
			# BEGIN ADVENTURING starts the game with whoever was added.
			_party.clear()
			_open_starting_party_menu()
			return
	_show()


## The party menu before the adventure starts (PARTY CREATION, or a game saved there):
## BEGIN ADVENTURING starts a new game with the party in it.
func _open_starting_party_menu() -> void:
	_starting_party = true
	_vm.ecl = null
	_vm.write_byte(EclVM.TRAINING_MASK, 0)
	_party_menu.tables = ClassTables.shared(_game_path)
	_party_menu.spells = SpellTable.shared(_game_path)
	_party_menu.types = _types
	_party_menu.game_path = _game_path
	_party_menu.game_won = false
	_party_menu.open(_party, 0)


var _starting_party := false
var _lost := false     # the party has fallen: a key goes back to the start menu


## The whole party is down in a fight: the original's end screen (GAME.OVR 0x6B37-0x6BAA; chat 132, DOSBox, check
## 84's goblins with every member at 1 HP, DONE QUIT each turn): one frame round the screen, THE END! (white, centred
## on row 1), THE MONSTERS REJOICE FOR THE PARTY / HAS BEEN DESTROYED (light green, box 2,5-37,22, wrapped) and
## PRESS ANY KEY TO CONTINUE (magenta) on row 24. The original then quits to DOS; ours' key goes back to the start
## menu (load a game or continue from the quick save). Ours showed its own THE PARTY HAS FALLEN. PRESS A KEY.
func _party_lost() -> void:
	_lost = true
	_vm.state = EclVM.State.DONE
	_message.text = ""
	_show()


func _draw_rejoice() -> void:
	_screen.clear()
	for c in 40:
		_screen.tile(c, 0, 22)
		_screen.tile(c, 23, 22)
	for r in range(1, 23):
		_screen.tile(0, r, 21)
		_screen.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		_screen.tile(p.x, p.y, 20)
	# Death Knights (game.json rejoice_title false; Combat 218, DOSBox lab combat218 f/q2, f/s2, two wipes at the bazaar
	# centre; Talonius' Pools postcbt.pas, read only: the window frame and the message box only): no THE END!.
	if GameData.game().get("rejoice_title", true):
		_screen.text(15, 1, "THE END!", GameScreen.WHITE)
	_screen.text(2, 5, "THE MONSTERS REJOICE FOR THE PARTY", GameScreen.GREEN)
	_screen.text(2, 6, "HAS BEEN DESTROYED", GameScreen.GREEN)
	_screen.text(0, 24, "PRESS ANY KEY TO CONTINUE", 13)
	_screen.update()


func _back_to_start() -> void:
	_lost = false
	_message.text = ""
	_start_menu = StartMenu.new() if _start_menu == null else _start_menu
	if _start_menu.get_parent() == null:
		add_child(_start_menu)
		_start_menu.chosen.connect(_on_start_chosen)
	_start_menu.visible = true
	SaveListScreen.quick_path = _save_path()     # the save/load list (Combat lane, QoL 5)
	_start_menu.open(_game_path, FileAccess.file_exists(_save_path()))
var _who_open := false   # a WHO menu's highlight has been put on the selected member
## The walking screen's digits as the original takes them (chat 122: the keypad's keys).
## A script's horizontal menu: the extended keys that light the first member (main chat 160; Home / End step it instead).
const MENU_FIRST_MEMBER_KEYS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_PAGEUP, KEY_PAGEDOWN, KEY_INSERT, KEY_DELETE]
## The walking screen: the extended keys that aren't the arrows light the first member there (main chat 160, DOSBox from
## check 20's start, End End then each: 3, 5, 9 (the keypad's PgDn, its middle key, PgUp), PgUp, PgDn, Ins, Del; 0 nothing).
const WALK_FIRST_MEMBER_KEYS := [KEY_PAGEUP, KEY_PAGEDOWN, KEY_INSERT, KEY_DELETE, KEY_3, KEY_5, KEY_9, KEY_KP_3, KEY_KP_5,
		KEY_KP_9]
const WALK_DIGITS := {KEY_8: KEY_UP, KEY_2: KEY_DOWN, KEY_4: KEY_LEFT, KEY_6: KEY_RIGHT, KEY_7: KEY_HOME, KEY_1: KEY_END,
		KEY_KP_8: KEY_UP, KEY_KP_2: KEY_DOWN, KEY_KP_4: KEY_LEFT, KEY_KP_6: KEY_RIGHT, KEY_KP_7: KEY_HOME, KEY_KP_1: KEY_END}
var _list_sel := 0   # a vertical menu's or WHO's highlight (the horizontal menus' is EclVM.menu_hl, chat 122)
var _stale_lit := -1  # a script's lit member left white while Up / Down light others (_move_menu_key, main chat 318)
var _stale_press := false   # _stale_lit left by a script prompt's Up / Down (rule press_step_two_rows, Combat 288)
var _stale_list_at := -1    # the list's lit member then: a later redraw of the list ends it


## A new game with the ready-made party: New Phlan at the start of the adventure.
## Every generator that rolls from one seed (--seed=, the lab's seed=, RECORD MY GAME).
func _seed_all(n: int) -> void:
	var from := RandomNumberGenerator.new()
	from.seed = n
	_vm._rng.seed = from.randi()
	dev_rng = RandomNumberGenerator.new()
	dev_rng.seed = from.randi()
	_door_rng.seed = from.randi()
	seed(from.randi())


## RECORD MY GAME (chat 70): a new session file as a game is loaded or started, its seed in every generator
## before the load, so the lab's replay (seed=<n>, then the load) rolls the same dice.
func _record_start(kind: String, letter: String = "") -> void:
	var files := {}
	if kind == "slot":
		var saves := GameData.save_folder(_game_path)     # the game's save folder (P165)
		for f in GameData.list_files(saves):
			var u := f.to_upper()
			if u == GameData.save_file(letter) or u.begins_with("CHRDAT%s" % letter.to_upper()):
				files[f] = GameData.real_path(saves.path_join(f))
		var c := CompanionSave.path(_game_path, letter)
		if FileAccess.file_exists(c):
			files[c.get_file()] = c
	elif kind == "quick":
		files["quick.cfg"] = _save_path()
	# A slot load keeps the script memory outside the save's image (main chat 73): the replay starts from a quick
	# save, so the header says what was there before the load (none: a fresh start; else a copy).
	var vm := {}
	if kind == "slot":
		vm["vm_fresh"] = _vm.mem.count(0) == _vm.mem.size() and _vm.hi.is_empty()
		if not vm["vm_fresh"]:
			vm["vm_mem"] = Marshalls.raw_to_base64(_vm.mem.compress(FileAccess.COMPRESSION_GZIP))
			vm["vm_size"] = _vm.mem.size()
			vm["vm_hi"] = var_to_str(_vm.hi)
	var n := GameRecorder.begin(kind, letter, files, vm)
	if n >= 0:
		_seed_all(n)


func _new_game() -> void:
	_record_start("new")
	CurseTraining.victory_start = false   # Curse's session flag after the win (main chat 200): cleared by a new game
	Conveniences.new_game()                # FULL EXPERIENCE KEPT on, the others off (Jeremy, 2026-12-11 16:45)
	_mode = Mode.WALK
	# A fresh start: no flags or places from an earlier game.
	_vm.mem.fill(0)
	_vm.typewriter = true    # chat 118: DS:0x4A00 as the game's start sets it
	_vm.hi.clear()
	_vm.shown_texts.clear()
	_wall_slots_reset()
	_vm.on_overland = false
	_vm.overland_band = 0
	_menu_was_wild = false
	GameClock.set_time(_vm, 0, 0)
	# The game's start (content/<game>/game.json "new_game"; main chat 181): Pool's set 3 block 0 at 11,9 facing
	# south; Curse's ECL2 block 1 at 7,13 facing east (Talonius' Curse gameinit.pas ResetGameState, eclvm.pas: script
	# 1 when no previous script is set; read only).
	var start: Dictionary = GameData.game().get("new_game", {})
	_vm.write_byte(EclVM.PARTY_X, int(start.get("x", NEW_GAME_PLACE.x)))
	_vm.write_byte(EclVM.PARTY_Y, int(start.get("y", NEW_GAME_PLACE.y)))
	_vm.write_byte(EclVM.PARTY_DIR, int(start.get("facing", NEW_GAME_PLACE.z)))
	# Champions (game.json new_game "square", main chat 269; DOSBox: the Player's save B, BEGIN ADVENTURING, the outpost's
	# place line 7,13 N 00:00): the party stands on the start's square from the first block on (no block of its start
	# loads a map); ours kept the square from before (8,8). Pool's and Curse's starts are as they were.
	if bool(start.get("square", false)):
		_pos = Vector2i(int(start.get("x", NEW_GAME_PLACE.x)), int(start.get("y", NEW_GAME_PLACE.y)))
		_facing = (int(start.get("facing", NEW_GAME_PLACE.z)) & 3) as DungeonView.Dir
	# Cells the game's start sets (game.json new_game "cells"; Silver Blades' difficulty, VETERAN: main chat 254).
	if start.has("wall_set"):
		_vm.wall_set = int(start.wall_set)     # Death Knights (Combat Chat 210)
	var cells: Dictionary = start.get("cells", {})
	for c in cells:
		_vm.write_byte(String(c).hex_to_int(), int(cells[c]))
	# Main chat 237 (DOSBox, Curse's real new game: PARTY CREATION, ADD from POOL, BEGIN ADVENTURING, the two opening
	# texts, camp save): the start goes through the main loop, which runs the block's init and then the walking menu,
	# no on-move and no square's event (Talonius' Pool v1.3 and Curse eclvm.pas GameLoop, read only). Ours ran 7,13's
	# event after the init (ECL2.1 0x9B86's bit mask: 0x6E7A 128, the original's 0).
	_enter_script(int(start.get("set", 3)), int(start.get("block", 0)), true, false)
	# Main chat 254: a start block that loads no area map (Silver Blades' ECL2.17: four texts, then NEW_ECL 16) runs
	# with the map shown as its own; else the next redraw (_ensure_area_script) entered the map's block over its first
	# PRESS menu (ours went straight to New Verdigris; DOSBox: the four texts first, data/c254/ng254). Pool's and Curse's
	# start blocks load their maps, so this is already so for them.
	_vm_map = _map_index
	# P218 (Jeremy, 2026-12-17: Silver's automap after a new game held a walked square apart from the party's; Combat
	# 286, ours `combat286/o_n4`: ECL2.17's dream marked 8,8, the square from before, on New Verdigris' page, then
	# the party arrived at 3,3): no square is walked until a block with a map of its own runs.
	_start_no_map = _vm.area_map.is_empty() and not bool(start.get("square", false)) \
			and not bool(GameData.game().get("maps_by_load_files", false))


var _start_no_map := false   # the new game's start block loaded no map (Silver's dream): the automap marks nothing


## Champions' moons (game.json "moons", main chat 269): their phase cells from a saved game `s` (a word a cell, as
## load_original_save's), or from the new game's cells when `s` is empty: the original's start menu and its party menu
## after loading a game not yet begun show the phases (DOSBox, the Champions lab: all three full at the start menu and
## for the shipped save A); ours' machine is empty until a game starts.
func _moons_from(s: PackedByteArray) -> void:
	var cells: Array = GameData.game().get("moons", {}).get("cells", []) + GameData.game().get("moons", {}).get("day_cells", [])
	var start: Dictionary = GameData.game().get("new_game", {}).get("cells", {})
	for c in cells:
		var a := String(c).hex_to_int()
		if s.is_empty():
			_vm.write_byte(a, int(start.get(c, 0)))
		elif 1 + 2 * (a - 0x4900) < s.size() or OriginalSave.cell_bytes():
			_vm.write_byte(a, OriginalSave.cell_at(s, a))


## Pool's start, when the game's description gives none.
const NEW_GAME_PLACE := Vector3i(11, 9, 2)
const CURRENT_BLOCK := 0x49F2    # the area's block, written after its init
const NO_COORDINATES := 0x49FB   # 1: no square on the place line, no AREA map (START.EXE 0x35A6)


## Testing aid for the lab: --keys=up,up,s,l,e,... presses each key (Godot key names, or
## "wait" for half a second), waits until the engine is idle and prints where the party is,
## the clock, what is on screen and the message, one line per key; then quits.
func _replay_keys(names: PackedStringArray) -> void:
	print("start  ", _state_line())
	_keys_replay = true
	for ki in names.size():
		var n := names[ki]
		_replay_left = names.slice(ki + 1)   # lab: what's left if F3 restarts the scene (P56)
		if n == "wait":
			await SafeWait.secs(self, 0.5)
		elif n.begins_with("program="):     # program=0:120 runs PROGRAM 0 with hall mask 120
			var a := n.trim_prefix("program=").split(":")
			_vm.write_byte(EclVM.TRAINING_MASK, int(a[1]) if a.size() > 1 else 0)
			_vm.program = int(a[0])
			_vm.state = EclVM.State.PROGRAM
			_after_vm()
		elif n.begins_with("find="):        # find=<event>: squares with that event number
			var ev := int(n.trim_prefix("find="))
			var found := []
			var mp: GeoMap = _maps[_map_index].map
			for y in GeoMap.SIZE:
				for x in GeoMap.SIZE:
					if mp.flag(x, y) & 127 == ev:
						found.append("%d,%d" % [x, y])
			print("   event %d at %s" % [ev, " ".join(found)])
			continue
		elif n.begins_with("area="):        # area=<set>:<block> enters that area's script (init)
			var a := n.trim_prefix("area=").split(":")
			_mode = Mode.WALK
			_enter_script(int(a[0]), int(a[1]))
		elif n == "create":                 # create: the start menu's PARTY CREATION
			_on_start_chosen("create", "")
		elif n == "party":                  # party: opens the party menu (PROGRAM 0, no training)
			_vm.write_byte(EclVM.TRAINING_MASK, 0)
			_vm.program = 0
			_run_program()
		elif n == "ending":                 # ending: plays the end-of-game screens
			_vm.program = 8
			_run_program()
		elif n.begins_with("screen="):      # screen=<png>: the open overlay's 320x200 picture (headless)
			var scr: GameScreen = _screen
			for o in [_combat, _combat._sheet, _party_menu, _camp, _temple, _treasure, _shop, _party_menu._sheet, _camp._sheet, _treasure._sheet, _sheet, _settings_screen]:
				if o != null and o.visible and o.get("_scr") != null:
					scr = o._scr
			for sl in [_camp.get("_save_list"), _party_menu.get("_save_list")]:
				if sl != null and sl.visible:
					scr = sl._scr                # the save list over camp / party menu (QoL 5)
			if _ending != null and _ending.visible:
				scr = _ending._screen   # the closing pictures (PROGRAM 8)
			if scr != null and scr.img != null:
				scr.img.save_png(n.trim_prefix("screen="))
			continue
		elif n == "automap":                # automap: the squares the automap holds, per map (lab)
			for k in _automap.visited:
				print("   automap %s: %d squares" % [k, (_automap.visited[k] as PackedByteArray).count(1)])
			continue
		elif n.begins_with("timed="):       # lab (chat 93): a .gbrrec's keys at their recorded times
			# (after seed= and load=; windowed with --anim the fight is paced as in play: Jeremy's holds_crash2 kept
			# all 99 lines of his log, where a key-by-key replay parted at line 17; tools/lab/treplay.sh)
			var tl := FileAccess.get_file_as_string(n.trim_prefix("timed=")).split("\n", false)
			_keys_replay = false   # chat 128: paced as in play
			var t0 := Time.get_ticks_msec()
			var timed_rows := []
			for li in range(1, tl.size()):
				var d0: Variant = JSON.parse_string(tl[li])
				if d0 is Dictionary and (d0 as Dictionary).has("k"):
					timed_rows.append(d0)
			for li in timed_rows.size():
				var d: Dictionary = timed_rows[li]
				# Main chat 306 (the Lead's 20:20 answer on checks 479 / 485): keys with the same "t" go in the same
				# frame, no wall clock between them, so a burst typed during a wait (a note, a text) can't miss it
				# when a loaded PC stalls a frame past the wait's end; a later "t" is still due by the clock.
				var same_frame: bool = li + 1 < timed_rows.size() and int(timed_rows[li + 1]["t"]) == int(d["t"])
				var due := t0 + int(d["t"])
				while Time.get_ticks_msec() < due:
					await SafeWait.frame(self)
				var tev := InputEventKey.new()
				var kn := String(d["k"])
				tev.keycode = OS.find_keycode_from_string(kn)
				var mods := String(d.get("m", ""))
				tev.alt_pressed = mods.contains("alt")
				tev.shift_pressed = mods.contains("shift")
				tev.ctrl_pressed = mods.contains("ctrl")
				if kn.length() == 1:
					tev.unicode = kn.unicode_at(0)
				tev.echo = int(d.get("e", 0)) == 1   # a held key's repeat (chat 128: recorded since then)
				tev.pressed = true
				print("   at ", _state_line())   # where the key finds the game (chat 109: where a replay parts)
				print("timed %d %s" % [int(d["t"]), kn])
				Input.parse_input_event(tev)
				if not same_frame:
					await SafeWait.frame(self)
				var tup := tev.duplicate()
				tup.pressed = false
				Input.parse_input_event(tup)
			print("timed done")
			_keys_replay = true
			continue
		elif n.begins_with("seed="):        # seed=<n>: every generator from n (a RECORD MY GAME replay, before its load)
			_seed_all(int(n.trim_prefix("seed=")))
			continue
		elif n.begins_with("tpseed="):      # tpseed=<hex>: the original's own dice from that seed (TpDice)
			TpDice.start(n.trim_prefix("tpseed=").hex_to_int())
		elif n == "quickall":               # quickall: the whole party on QUICK in the open fight (lab)
			while _battle_begins:           # chat 39: the fight opens after A BATTLE BEGINS... (--anim)
				await SafeWait.frame(self)
			_combat.quick_all()
		elif n.begins_with("planprep="):    # planprep=<plan file>: each member's QUICK flag as the plan's round 1 wants (lab, chat 96)
			PlanFight.prepare(self, n.trim_prefix("planprep="))
		elif n.begins_with("planfight="):   # planfight=<plan file>: the open fight played by a plan (lab, chat 96; scripts/dev/plan_fight.gd)
			while _battle_begins:
				await SafeWait.frame(self)
			await PlanFight.run(self, n.trim_prefix("planfight="))
		elif LabHooks.handles(n):          # the side lane's lab keys (scripts/combat/lab_hooks.gd)
			if await LabHooks.handle(self, n):
				continue
		elif n == "magic":                  # magic: Alt-M in the open fight (the party's QUICK members cast)
			while _battle_begins:
				await SafeWait.frame(self)
			_combat.toggle_magic()
		elif n == "tplog":                  # tplog prints the dice drawn since tpseed= (and clears)
			for l in TpDice.log:
				print("   ", l)
			TpDice.log.clear()
		elif n.begins_with("combatseed="):  # combatseed=<n>: event fights roll from seed n (lab)
			CombatScreen.dev_seed = int(n.trim_prefix("combatseed="))
			continue
		elif n == "autowin":                # autowin: the next scripted fight is won at once (dev)
			_combat.dev_auto_win = true
			continue
		elif n == "shortcutwin":            # shortcutwin: the Player's logged shortcut win in the open fight (chat 70)
			# As tools/original_player game.py _shortcut_win does in the original at the fight's first poll:
			# every monster HP 0 (+0x11B), status dead (+0x10C), out of the fight (+0x10D 0: ours' `down`),
			# no blows or spells left; the fight then goes on by its own rules (no `decided`).
			while _battle_begins:
				await SafeWait.frame(self)
			if _combat._combat != null:
				for c in _combat._combat.combatants:
					if c.team == 1:
						c.who.hp = 0
						c.who.status = PartyMember.STATUS_DEAD
						c.down = true
						c.init = 0
						c.attacks = 0
						c.pending = {}
				print("   SHORTCUT win: %d monsters HP 0, dead" % _combat._combat.combatants.filter(func(c): return c.team == 1).size())
			continue
		elif n == "cells":                  # cells: where everyone stands in the fight on screen
			print("   distance %d, party square %d,%d facing %d" % [_combat._distance, _combat._px, _combat._py, _combat._facing])
			for k in 3:
				print("   side of %d,%d facing %d: %d" % [_combat._px + k * Placement.SQUARE_STEP[_combat._facing].x,
					_combat._py + k * Placement.SQUARE_STEP[_combat._facing].y, _combat._facing,
					_combat._field.side(_combat._px + k * Placement.SQUARE_STEP[_combat._facing].x, _combat._py + k * Placement.SQUARE_STEP[_combat._facing].y, _combat._facing)])
			for c in _combat._combatants:
				print("   %s %-16s %d,%d" % ["party  " if c.team == 0 else "monster", c.who.name, c.cell.x, c.cell.y])
			continue
		elif n.begins_with("shot="):        # shot=<png path> saves the window (not headless)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(n.trim_prefix("shot="))
		elif n.begins_with("tour="):        # tour=x;y walks there a step at a time, playing what comes
			var a := n.trim_prefix("tour=").split(";")
			await _tour(Vector2i(int(a[0]), int(a[1])))
			print("   at ", _state_line())
			continue
		elif n.begins_with("answers="):     # answers=a;b;c: letters the tour gives to script menus
			_tour_answers = Array(n.trim_prefix("answers=").split(";"))
			continue
		elif n.begins_with("vm="):          # vm=<file>: the script memory before a RECORD MY GAME slot load (main chat 73)
			var vf := n.trim_prefix("vm=")
			if vf == "fresh":
				_vm.mem.fill(0)
				_vm.hi.clear()
			else:
				var cf := ConfigFile.new()
				cf.load(vf)
				var raw := Marshalls.base64_to_raw(str(cf.get_value("vm", "mem", "")))
				_vm.mem = raw.decompress(int(cf.get_value("vm", "size", 0)), FileAccess.COMPRESSION_GZIP)
				_vm.hi = str_to_var(str(cf.get_value("vm", "hi", "{}")))
			continue
		elif n.begins_with("load="):        # load=<letter> loads the original's SAVGAM<letter>.DAT
			load_original_save(n.trim_prefix("load="))
		elif n.begins_with("say="):         # say=<text> answers INPUT_STRING / INPUT_NUMBER
			_on_typed(n.trim_prefix("say="))
		elif n.begins_with("peek="):        # peek=<hex address>:<count> prints ECL memory bytes (lab)
			var a := n.trim_prefix("peek=").split(":")
			var at := a[0].hex_to_int()
			var out := PackedStringArray()
			for k in (int(a[1]) if a.size() > 1 else 16):
				out.append(str(_vm.read_byte(at + k)))
			print("   peek %X: %s" % [at, " ".join(out)])
			continue
		elif n.begins_with("mem="):         # mem=<hex address>:<value> writes ECL memory
			var a := n.trim_prefix("mem=").split(":")
			_vm.write_byte(a[0].hex_to_int(), int(a[1]))
		elif n.begins_with("at="):          # at=x;y;dir places the party (dir 0..3 = N E S W)
			var a := n.trim_prefix("at=").split(";")
			_pos = Vector2i(int(a[0]), int(a[1]))
			_facing = (int(a[2]) if a.size() > 2 else 0) as DungeonView.Dir
			_sync_position_to_vm(_facing)
			_show()
		elif n.begins_with("scroll="):      # scroll=<index>:<spell name>: a magic-user scroll
			var a := n.trim_prefix("scroll=").split(":")
			var table := SpellTable.shared(_game_path)
			var rec := PackedByteArray()
			rec.resize(GameItem.SIZE)
			var label := "Scroll".to_ascii_buffer()
			rec[0] = label.size()
			for i in label.size():
				rec[1 + i] = label[i]
			rec[46] = 61
			rec.encode_u16(55, 1)
			for id in range(1, SpellTable.named_count() + 1):
				if table.name_of(id).strip_edges().to_upper() == a[1].replace("_", " ").to_upper():
					rec[60] = id
			_party[int(a[0])].items.append(GameItem.from_record(rec))
		elif n.begins_with("gold="):        # gold=<party index>:<platinum pieces>
			var a := n.trim_prefix("gold=").split(":")
			_party[int(a[0])].money[4] = int(a[1])
		elif n.begins_with("xp="):          # xp=<party index>:<experience>
			var a := n.trim_prefix("xp=").split(":")
			_party[int(a[0])].experience = int(a[1])
		elif n.begins_with("sheet="):       # sheet=<index>: what the character sheet shows
			for sh in [_sheet, _camp._sheet, _party_menu._sheet]:
				if sh != null and sh.visible:
					print(sh.screen_text())
			continue
		elif n == "partystats":      # partystats: each member's levels, HP, THAC0, slots, damage and weapon (chat 97: was "party", shadowed by the party menu key)
			for m in _party:
				print("   %-15s lv %s xp %d hp %d/%d rolled %d thac0 %d saves %s slots %s ha %d gp %d book %d items %d dmg %s weapon %s" % [m.name,
					str(m.raw.slice(0x96, 0x9E)), m.experience, m.hp, m.hp_max, m.hp_rolled, 60 - m.base_thac0_60,
					str(m.saves), str(m.spell_slots), m.half_attacks, m.wealth_copper() / 200, m.spell_book.count(1), m.items.size(), str(m.damage), str(m.weapon.type) if m.weapon != null else "none"])
			continue
		elif n.begins_with("click"):        # click<n>: mouse button n (1 if none) off any menu (a RECORD MY GAME click no screen made keys)
			var mb := InputEventMouseButton.new()
			mb.button_index = (int(n.trim_prefix("click")) if n.length() > 5 else 1) as MouseButton
			mb.position = Vector2(-4000, -4000)
			mb.global_position = mb.position
			mb.pressed = true
			Input.parse_input_event(mb)
			var mb_up := mb.duplicate()
			mb_up.pressed = false
			Input.parse_input_event(mb_up)
		else:
			var ev := InputEventKey.new()
			# Modifiers (a RECORD MY GAME replay, main chat 73): alt+m is Alt-M (the fight's MAGIC ON / OFF).
			while n.length() > 1 and (n.begins_with("alt+") or n.begins_with("shift+") or n.begins_with("ctrl+")):
				var mod := n.get_slice("+", 0)
				n = n.substr(mod.length() + 1)
				ev.alt_pressed = ev.alt_pressed or mod == "alt"
				ev.shift_pressed = ev.shift_pressed or mod == "shift"
				ev.ctrl_pressed = ev.ctrl_pressed or mod == "ctrl"
			var key_name: String = {"enter": "Enter", "esc": "Escape", "home": "Home", "end": "End", "pgup": "PageUp", "pgdn": "PageDown",
				"up": "Up", "down": "Down", "left": "Left", "right": "Right"}.get(n, n.to_upper())
			ev.keycode = OS.find_keycode_from_string(key_name)
			if n.length() == 1:
				ev.unicode = n.to_upper().unicode_at(0)   # so a typed answer's box takes it (P53)
			ev.pressed = true
			Input.parse_input_event(ev)
			var up := ev.duplicate()
			up.pressed = false
			Input.parse_input_event(up)
		# Chat 44: until the engine is idle (a script DELAY or a walk is over), at least 4 frames; the ceiling is
		# 300 frames and 5 s, whichever is later. 300 frames alone made a check hang on frame time: with fast
		# frames a chain of DELAYs outlasted them and the next key landed mid-text (checks 21 and 24 with
		# Combat Chat 15's automap).
		var t_end := Time.get_ticks_msec() + 5000
		var i := 0
		while i < 300 or Time.get_ticks_msec() < t_end:
			await SafeWait.frame(self)
			if i > 3 and not _busy:
				break
			i += 1
		print(n.rpad(6), " ", _state_line())
	get_tree().quit()


var _tour_answers := []


## Lab: one key press as the replay sends it.
func _press(n: String) -> void:
	# Chat 123: the lab's bots and tours still pick a script menu's item by its number (the original's keys don't:
	# see the menu's digits in _unhandled_input); only this lab path does, never a key typed or replayed.
	_lab_digit = n.length() == 1 and n >= "1" and n <= "9"
	var ev := InputEventKey.new()
	var key_name: String = {"enter": "Enter", "esc": "Escape", "up": "Up", "down": "Down",
		"left": "Left", "right": "Right"}.get(n, n.to_upper())
	ev.keycode = OS.find_keycode_from_string(key_name)
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := ev.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	for i in 4:
		await SafeWait.frame(self)
	_lab_digit = false


var _lab_digit := false


## Lab: up to 60 frames for a step to play out. Chat 17: over once nothing has been busy for
## 8 frames in a row (a fixed 60 frames were most of a coverage run's time).
func _step_wait() -> void:
	var quiet := 0
	for i in 60:
		await SafeWait.frame(self)
		quiet = quiet + 1 if not _busy and _timer.is_stopped() and not _redrawing() else 0
		if quiet >= 8:
			return


## Lab: walks to a square one step at a time and plays out whatever happens with the same
## policy as the lab's tour.py for the original (Enter on prompts, COMBAT on encounters, quick
## fights, CONTINUE BATTLE no, leave the treasure, BASH locked doors, script menus from answers= or their
## first item), printing each new message and menu.
func _tour(goal: Vector2i) -> void:
	var steps := 0
	var deadline := Time.get_ticks_msec() + 600000
	_said = ""
	_door_tries.clear()     # a few tries at each locked door per walk
	while Time.get_ticks_msec() < deadline:
		await SafeWait.frame(self)
		if _lost:
			print("   the party has fallen")
			return
		if tour_stop and not _combat.visible and not _treasure.visible and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
			tour_stop = false
			print("   tour stopped short of %s" % goal)
			return
		if await _auto_handle():
			if _auto_gave_up:
				_auto_gave_up = false
				print("   LOCKED, BASH used up -> EXIT; gave up on %s" % goal)
				return
			continue
		if _pos == goal:
			return
		steps += 1
		if steps > 150:
			print("   gave up on %s" % goal)
			return
		var path := _find_path(_pos, goal)
		if path.size() < 2:
			print("   no route from %s" % _pos)
			return
		var d := DungeonView.DELTA.find(path[1] - _pos)
		var before := _pos
		var area_before := "%d:%d" % [_vm_file, _vm_block]
		if _vm.on_overland:
			# In the wilderness the arrows move the party that way; they don't turn it (chat 13:
			# turning right towards a square to the north walked the party east for an hour).
			await _press(["up", "right", "down", "left"][d])
		else:
			while int(_facing) != d and not _lost:
				await _press("right" if (d - int(_facing) + 4) % 4 != 3 else "left")
			await _press("up")
		await _step_wait()
		if _pos == before and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE] and _door_options == "" \
				and not _combat.visible and _message.text.strip_edges() == "" and not _vm.on_overland:
			# A step the area's script refuses without a word may be a secret door not found
			# yet (Yarash's pyramid: the step script rolls for each member on arrival, better
			# when SEARCHing; 0x4A4F holds the doors found). Search, step off and back on, and
			# try again, a few times.
			var key := "%d:%d,%d,%d" % [_map_index, before.x, before.y, d]
			var tries := int(_secret_tries.get(key, 0))
			if tries < 6 and await _search_again(before, d):
				_secret_tries[key] = tries + 1
				continue
			print("   blocked at %s" % _pos)
			return
		while await _auto_handle():
			await SafeWait.frame(self)
		if _pos == before and _door_retry:
			# A locked door that didn't open this time: try it again (the tries are counted).
			_door_retry = false
			continue
		if _pos == before and area_before == "%d:%d" % [_vm_file, _vm_block]:
			# The square ahead turned the party back (a guarded door, a refusal): go round it.
			_refused["%d:%d,%d,%d" % [_map_index, before.x, before.y, d]] = true
			if path[1] == goal:
				print("   %s refuses entry; gave up" % goal)
				return


## Lab: steps off `at` (not towards `blocked`) and back on with SEARCH on, so the square's
## script looks for a secret door again; SEARCH goes back as it was. False if it can't.
func _search_again(at: Vector2i, blocked: int) -> bool:
	if _vm.on_overland:
		# The wilderness has no secret doors, and its arrows move rather than turn (chat 13:
		# the turning loop below walked a party east across 8:27 for an hour).
		return false
	var was := _searching
	_searching = true
	_vm.write_byte(SEARCH_FLAG, 1)
	var ok := false
	for k in 4:
		if k == blocked:
			continue
		var next: Vector2i = at + DungeonView.DELTA[k]
		var path := _find_path(at, next)
		if path.size() != 2:
			continue
		while int(_facing) != k and not _lost:
			await _press("right" if (k - int(_facing) + 4) % 4 != 3 else "left")
		await _press("up")
		await _step_wait()
		while await _auto_handle():
			await SafeWait.frame(self)
		if _pos != next:
			continue
		var back := (k + 2) % 4
		while int(_facing) != back and not _lost:
			await _press("right" if (back - int(_facing) + 4) % 4 != 3 else "left")
		await _press("up")
		await _step_wait()
		while await _auto_handle():
			await SafeWait.frame(self)
		ok = _pos == at
		break
	_searching = was
	_vm.write_byte(SEARCH_FLAG, 1 if was else 0)
	if ok:
		print("   searching for a secret door at %s" % at)
	return ok


var _said := ""
var _secret_tries := {}     # the tour's tries at each refused step ("map:x,y,dir")
var _refused := {}     # the tour's steps the game turned back ("map:x,y,dir")
var _auto_gave_up := false
## Lab (PlayBot): set to end the current tour at the next quiet moment (a hurt party stops
## to rest instead of walking on into the next wandering monster).
var tour_stop := false
var _menu_seen := {}
## Called before a fight's or screen's default handling; a playthrough bot sets it to take
## over (return true when it handled the moment itself).
var auto_hook: Callable = Callable()
var _shadow: ShadowExplorer = null     # dev: tries the choices not taken (--branches=)
## Dev (M6 coverage runs, chat 14): a harness records each step and the choices that follow it,
## and later puts the game back (dev_snapshot / dev_restore) to play another choice for real.
var dev_restores := 0       # dev_restore calls so far (the bot's repeated-question counts start again)
var dev_no_draw := false      # --no-draw (lab, dev builds): _show skips the drawing (chat 17)
var dev_step_hook: Callable = Callable()     # (direction) as a step starts in walk mode
var dev_choice_hook: Callable = Callable()   # (choice) as a script menu takes a choice
var dev_typed_hook: Callable = Callable()    # (text) as a script's question takes an answer


## Lab: plays whatever is on screen with the tour's policy (Enter on prompts, quick fights,
## the first menu choice or the next answer, leave shops). Returns true if something was
## open or running (the caller should keep waiting), false when the party is free to move.
func _auto_handle() -> bool:
	if _lost:
		return false
	if _busy:
		if _timer.is_stopped():
			# Busy with nothing to end it (seen on the wilderness, lizard men at 8:27 34,20:
			# a bot run sat here 40 minutes). Say so, and go on as the timer would.
			print("!! busy with no timer running: ", _state_line())
			if _vm.state == EclVM.State.WAIT or not _walk_path.is_empty():
				_on_timer()
			else:
				_busy = false
		return true
	var text := _message.text.strip_edges()
	if _vm.state == EclVM.State.MENU:
		text += "  [" + " ".join(_vm.menu) + "]"
	if text != "" and text != _said:
		print("   ", text.replace("\n", " / "))
		_said = text
		if _shadow != null and _vm.state == EclVM.State.MENU:
			_shadow.explore(_vm)
	if auto_hook.is_valid() and await auto_hook.call():
		return true
	if _ending != null and _ending.visible:
		# The closing pictures (PROGRAM 8 after Tyranthraxus): page through them.
		await _press("enter")
		return true
	if _combat.visible:
		if _combat._asking_continue:
			print("   CONTINUE BATTLE -> N")
			await _press("n")
		elif _combat._result != 0:
			print("   (fight over: result %d)" % _combat._result)
			await _press("enter")
		elif _combat._combat != null and _combat._combat.active >= 0 \
				and not _combat._combatants[_combat._combat.active].quick:
			await _press("q")
		return true
	if _treasure.visible:
		if _treasure._amount_open:
			await _press("esc")
		elif _treasure._page == 0:
			await _press("enter")
		elif _treasure._asking_exit:
			await _press("n")
		else:
			print("   (treasure: %s)" % _treasure._spoils.describe() if _treasure._spoils.has_method("describe") else "   (treasure)")
			await _press("e")
		return true
	if _shop.visible or _temple.visible or _camp.visible or _party_menu.visible or _sheet.visible:
		if _shop.visible:
			print("   (shop: %s)" % ", ".join(_shop._items.map(func(it): return "%s %d" % [it.name, it.price])))
			_shop._exit()
			return true
		print("   (screen open: leaving %s)" % ", ".join([[_temple, "temple"], [_camp, "camp"],
			[_party_menu, "party menu"], [_sheet, "sheet"]].filter(func(p): return p[0].visible).map(func(p): return p[1])))
		if _party_menu.visible and not _sheet.visible:
			await _press("b")          # BEGIN ADVENTURING
			return true
		await _press("esc")
		if _temple.visible or _camp.visible or _party_menu.visible or _sheet.visible:
			await _press("e")
		return true
	if _door_options != "":
		# A player sends the thief first, then Knock, then bashes; each can be tried again,
		# as in the original (a few tries a door, then gives up).
		var key := "%d,%d,%d,%d" % [_map_index, _pos.x, _pos.y, _door_side]
		var tries: int = _door_tries.get(key, 0)
		_door_tries[key] = tries + 1
		if tries < 6:
			for c in ["P", "K", "B"]:
				if c in _door_options and (c != "K" or _knock_caster() != null):
					print("   LOCKED -> %s (try %d)" % [c, tries + 1])
					_door_retry = true
					await _press(c.to_lower())
					return true
		await _press("e")
		_auto_gave_up = true
		return true
	if _vm.state == EclVM.State.INPUT:
		var said_text: String = _tour_answers.pop_front() if not _tour_answers.is_empty() else "x"
		if _vm.input_numeric and not said_text.is_valid_int():
			said_text = "0"     # chat 122: a number input asks again for "x" now (as the original); 0 as "x" gave before
		print("   >> typed ", said_text)
		_on_typed(said_text)
		return true
	if _vm.state == EclVM.State.MENU:
		var one: bool = _vm.menu.size() == 1
		var k: String = "1" if one or _tour_answers.is_empty() else String(_tour_answers.pop_front())
		# A menu answered the same way twice already (a loop such as "WILL YOU GO AGAIN?"):
		# take its last choice this time.
		var body := _message.text.strip_edges()
		var cut := body.rfind("\n\n")
		var key := " ".join(_vm.menu) + "|" + (body.substr(0, cut) if cut > 0 else body).right(50) + "|%s" % _pos
		if not one and _tour_answers.is_empty():
			_menu_seen[key] = int(_menu_seen.get(key, 0)) + 1
			if int(_menu_seen[key]) > 2:
				var way_out := false
				for i in _vm.menu.size():
					if String(_vm.menu[i]).strip_edges().to_upper() in ["NO", "LEAVE", "EXIT", "QUIT", "DONE"]:
						k = str(i + 1)
						way_out = true
				if not way_out or int(_menu_seen[key]) > 5:
					# No way out offered (WHO WILL OPEN IT? asked again while the first member
					# can't: chat 13, Valjevo's trap door), or the way out only asks again (chat 15:
					# 7:23's "DO YOU REALLY MEAN NOKNOK?", where NO asks for the word again): the
					# next choice each time.
					k = str((int(_menu_seen[key]) - 1) % mini(_vm.menu.size(), 9) + 1)
		if not one:
			print("   >> ", k)
		await _press(k)
		return true
	if _vm.state in [EclVM.State.RUNNING, EclVM.State.WAIT]:
		return true
	return false


func _state_line() -> String:
	var screen := "walk"
	for pair in [[_shop, "shop"], [_sheet, "sheet"], [_combat, "combat"], [_treasure, "treasure"],
			[_camp, "camp"], [_temple, "temple"], [_party_menu, "party"]]:
		if pair[0].visible:
			screen = pair[1]
	var effects := []
	for m in _party:
		for a in m.affects:
			effects.append("%s:%d/%d" % [m.name.substr(0, 6), int(a.effect), int(a.minutes)])
	var text := _message.text
	if _party_menu.visible:
		text = _party_menu.screen_text()
	elif _camp.visible:
		text = _camp.state_text()
	var place := "%d,%d %s %s" % [_pos.x, _pos.y, "NESW"[_facing], GameClock.text(_vm)]
	if _vm.on_overland:
		place = "wild " + _overland_place()
	return "%s %s ecl%d:%d vm=%d | %s | %s" % [place,
		screen, _vm_file, _vm_block, _vm.state, " ".join(effects), text.replace("\n", " / ").left(160)]


## Alt+Enter / F11 switch full screen on any screen (side lane, DisplayMode).
func _input(event: InputEvent) -> void:
	if DisplayMode.handle_key(get_tree(), event):
		get_viewport().set_input_as_handled()
		return
	# P56 (Jeremy's exception, 2026-11-14): F3 quick-loads from any part of the game, fights,
	# camp, shops, sheets and events included. Off the plain walking screen the whole game
	# scene is started afresh and loads the quick save as it starts (every screen's timers and
	# waits go with it); on the walking screen the usual path below does it.
	# Plain F3 only (main chat 161): with Shift, Ctrl or Alt it is the original's own key (Shift+F3 is VIEW at a shop).
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F3 \
			and not ((event as InputEventKey).shift_pressed or (event as InputEventKey).ctrl_pressed \
			or (event as InputEventKey).alt_pressed) and _game_path != "" and not (_start_menu != null and is_instance_valid(_start_menu) and _start_menu.visible) \
			and FileAccess.file_exists(_save_path()) and _quick_load_needs_reset():
		get_viewport().set_input_as_handled()
		_reload_quick = true
		get_tree().reload_current_scene()
		return
	if event is InputEventKey and event.pressed and (event as InputEventKey).keycode == KEY_H \
			and _fight_log_key(event as InputEventKey):
		# P202 (QoL, Jeremy 2026-12-14, through the desk): H opens the message log in a fight too, wherever the fight
		# waits for the player's key (its menu, DONE's, MOVE, the aim): no word of those menus starts with H in Pool,
		# Curse or Silver Blades and the original takes no H there (MOVE drops any letter: Talonius' Curse combat.pas
		# MoveMenu, read only). Straight to the fight's area's lines, newest first; H closes it, Esc / E go back.
		get_viewport().set_input_as_handled()
		if _msg_screen == null:
			_msg_screen = MessageScreen.new()
			add_child(_msg_screen)
		move_child(_msg_screen, -1)
		_msg_screen.open(_msg_log, true)


## P202: H in a fight opens the log only while the fight waits for the player's key (its menu, DONE's, MOVE, the aim), with no
## line, note, question, sheet or result on the screen; never in a lab run or a replay (_msg_log_keys).
func _fight_log_key(ev: InputEventKey) -> bool:
	if _combat == null or not _combat.visible or not _msg_log_keys(ev) or (_msg_screen != null and _msg_screen.visible):
		return false
	if _combat.get("_combat") == null or int(_combat.get("_result")) != 0 or String(_combat.get("_flash")) != "" \
			or bool(_combat.get("_bare")) or not String(_combat.get("_cmode")) in ["menu", "done", "move", "aim", "manual"]:
		return false
	var sh = _combat.get("_sheet")
	if sh != null and (sh as Control).visible:
		return false
	for q in ["_asking_continue", "_asking_ally", "_asking_abort", "_asking_flame", "_asking_flame_abort", "_asking_flee"]:
		if bool(_combat.get(q)):
			return false
	return bool(_combat.call("_player_waits"))


## The quick load restarts the scene first when anything but the plain walking screen is up.
static var _reload_quick := false
static var _replay_left := PackedStringArray()


func _quick_load_needs_reset() -> bool:
	for o in [_shop, _sheet, _combat, _treasure, _camp, _temple, _party_menu]:
		if o != null and o.visible:
			return true
	if _ending != null and is_instance_valid(_ending):
		return true
	return _busy or _door_options != "" or _lost or not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]


func _unhandled_input(event: InputEvent) -> void:
	if _battle_begins:
		# Chat 131 (DOSBox at speed 4, check 84's goblins, the BIOS buffer watched): a held key's repeats count as
		# keys here too: the setup's reads (START.EXE 0x899:0x122 -> 0x89E9: read a key, then empty the buffer
		# keeping the last) clear what came before, and repeats typed after the last one reach the first menu
		# (Q held from 0.45 s after COMBAT: its repeats at 0.99 and 1.03 s made RHIANNON QUICK). Ours dropped them.
		if _battle_keep and event is InputEventKey and event.is_pressed():
			_battle_keys.append(event as InputEventKey)   # they reach the fight in order (chat 126; Combat Chat 58)
		return
	if _game_path == "" or not event.is_pressed() or _shop.visible or _sheet.visible or _combat.visible \
			or _treasure.visible or _camp.visible or _temple.visible or _party_menu.visible:
		return
	if _lost and event is InputEventKey:
		get_viewport().set_input_as_handled()
		_back_to_start()
		return
	if _pic_missing and event is InputEventKey:
		# The PIC NOT FOUND pause (_pic_not_found): the key ends it, then the script's DELAY runs.
		get_viewport().set_input_as_handled()
		_pic_missing = false
		_vm.pic_pause = false
		_vm.resume()
		_after_vm()
		_show()
		return
	if _mode != Mode.WALK and event is InputEventKey and (event as InputEventKey).keycode == KEY_F3 \
			and not ((event as InputEventKey).shift_pressed or (event as InputEventKey).ctrl_pressed \
			or (event as InputEventKey).alt_pressed):
		_quick_load()
	elif lab_keys and event is InputEventKey and (event as InputEventKey).keycode == KEY_TAB:
		_mode = ((_mode + 1) % 3) as Mode
	elif _mode == Mode.WALK:
		var key := (event as InputEventKey).keycode if event is InputEventKey else KEY_NONE
		var kev := event as InputEventKey
		if kev != null and kev.ctrl_pressed and not kev.alt_pressed and key == KEY_M:
			# Chat 129 (DOSBox, 3:0's tavern from s46sp4): Ctrl+M types 0x0D, Enter's code: it continues a PRESS
			# <ENTER> page and SELECTs the lit member at WHO WILL GAMBLE?, as Enter does (and does nothing on the
			# walking screen, as Enter). Ctrl+Enter (0x0A), Ctrl+J and Ctrl+[ do nothing at the page. Ours dropped
			# it with the other Ctrl keys. The event becomes Enter here (the recorder's _input has kept Ctrl+M).
			kev.ctrl_pressed = false
			kev.keycode = KEY_ENTER
			kev.physical_keycode = KEY_ENTER
			kev.key_label = KEY_ENTER
			kev.unicode = 0
			key = KEY_ENTER
		elif kev != null and (kev.ctrl_pressed or kev.alt_pressed) \
				and not (key >= KEY_F1 and key <= KEY_F12) and key != KEY_ESCAPE:
			if _ext_first_member_key(kev) and not _busy and not _party.is_empty() and _door_options == "":
				if _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
					_vm.selected = 0       # main chat 161: Alt+letter / digit, Ctrl+Left etc. (DOSBox)
					_vm.walk_selected = 0
				elif _vm.state == EclVM.State.MENU and not _vm.menu_vertical and _vm._menu_kind not in ["who", "press"]:
					_vm.selected = 0
					_vm.list_lit = 0
				_show()
			# Chat 128 (DOSBox, 2:20 from check 46's start): Alt+A and Ctrl+A do nothing on the walking screen (DOS
			# types Alt+letter as an extended key with the letter's scan code and Ctrl+letter as a control code, none
			# of them a walking word); Shift+A is AREA as A is. Ours took Alt+A and Ctrl+A as A. The arrows and digits
			# with Ctrl or Alt are other extended codes too.
			get_viewport().set_input_as_handled()
			return
		if _busy and _text_skip(event):
			get_viewport().set_input_as_handled()
			return
		if _busy or (_ending != null and _ending.visible):
			# Chat 153: the closing pictures (PROGRAM 8, GAME.OVR 0x20948 and its animation 0x206A3) read no key either;
			# what is typed waits for the PRESS BUTTON OR RETURN menu after KNOWING THAT TYRANTHRAXUS... (ours opened
			# VIEW over the pictures on V and dropped Enter).
			# Chat 130 (DOSBox, 7:26's river at speed 4, Right held 0.6 s into THE RIVER'S STENCH DRIVES YOU BACK. and
			# let go during it): the BIOS keeps a held key's repeats through a script's wait like any key, and the read
			# after it takes them: a second note, then the keys typed during that one (Up then Left: only Left). Ours
			# dropped the repeats: one note, and Up and Left both acted.
			if event is InputEventKey:
				_type_ahead_add(event as InputEventKey)
			get_viewport().set_input_as_handled()
			return
		if _redrawing() and event is InputEventKey:
			_type_ahead_add(event as InputEventKey)   # chat 128: the view's redraw; a held key's repeats are keys too
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey and WALK_DIGITS.has(key) and _door_options == "" \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			# Chat 122 (DOSBox, 5:3 from check 457's start): the walking screen takes the digits as the keypad's keys
			# (a DOS keypad with Num Lock on types them): 8 a step, 2 round, 4 / 6 left / right, 7 / 1 the member
			# above / below (Home / End); 3, 5, 9 and 0 nothing. Ours took none of them.
			var moved := InputEventKey.new()
			moved.keycode = WALK_DIGITS[key]
			moved.physical_keycode = WALK_DIGITS[key]
			moved.pressed = true
			event = moved
			key = moved.keycode
		if event is InputEventKey and key in [KEY_ENTER, KEY_KP_ENTER] and _door_options == "" \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] \
				and bool(GameData.game().get("menus", {}).get("walk_enter_takes_lit", false)):
			# Main chat 230 (DOSBox twice, Curse's Pit level 2 from the Player's p103d4_ready): Curse's walking menu takes
			# Enter as its lit word: after a load (AREA lit) Enter opens the area map and Enter again closes it; after S
			# (SEARCH lit) each Enter toggles SEARCH. Space does nothing. Pool's Enter does nothing there (chat 122).
			var words := _walk_words()
			var lit := OS.find_keycode_from_string(String(words[EclVM.menu_lit(words.size())]))
			var as_word := InputEventKey.new()
			as_word.keycode = lit
			as_word.physical_keycode = lit
			as_word.pressed = true
			event = as_word
			key = lit
		if event is InputEventKey and key in [KEY_A, KEY_C, KEY_V, KEY_S, KEY_L] and not _move_mode and _kov() \
				and _door_options == "" and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			# Main chat 339 (DOSBox pdlab, Pools' overland after the cave's guards, YES: MOVE ENCAMP, V did nothing,
			# `g339/pd/gx1_H_gx9` k31; Talonius' Pools explore.pas MapMainMenu, read only: the area map's menu holds only
			# the MOVE and ENCAMP slots): the other walking words' letters do nothing there. Ours opened VIEW on V.
			get_viewport().set_input_as_handled()
			return
		if not _vm.place_blank.is_empty() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] \
				and (key in [KEY_A, KEY_V, KEY_E, KEY_L, KEY_C, KEY_S, KEY_HOME, KEY_END] or event.is_action("ui_up") \
				or event.is_action("ui_down") or event.is_action("ui_left") or event.is_action("ui_right")) \
				and not (_move_mode and key == KEY_E) \
				and not (_move_game() and not _move_mode and (event.is_action("ui_left") or event.is_action("ui_right"))):
			# The words that redraw the place line (main chat 111; chat 115: SEARCH at 5:6), and any step or turn,
			# a refused step too (chat 115, DOSBox: 5:5, Up into the next hedge shows N 12:44 with its question).
			# Combat 232 (Death Knights, DOSBox lab combat232 f/n2-o3: ECL2.50 0x8F84's DAMAGE at 15,14, then EXIT): in a
			# move-mode game Enter on move mode's EXIT and Left / Right moving the walking menu's light leave the line
			# blank (main chat 281's rule for _place_left below); Up, the member above, draws it (f/o3). Ours drew it.
			_vm.place_blank = []
		if not _place_left.is_empty() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] \
				and (key in [KEY_A, KEY_V, KEY_E, KEY_L, KEY_C, KEY_S, KEY_HOME, KEY_END] or event.is_action("ui_up") \
				or event.is_action("ui_down") or event.is_action("ui_left") or event.is_action("ui_right")) \
				and not (_move_mode and key == KEY_E):
			# Main chat 281 (DOSBox, Silver's save G into the mine: Enter on move mode's EXIT kept "44,36 E 18:24",
			# the first turn drew 50,50 N): leaving move mode redraws only row 24 (_move_menu_key).
			_place_left = []      # chat 119: as the blank line's (DOSBox: SEARCH after Podol Plaza's arrival)
		if not _vm.place_drawn.is_empty() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] \
				and key in [KEY_A, KEY_V, KEY_E, KEY_L, KEY_C, KEY_S, KEY_HOME, KEY_END]:
			_vm.place_drawn = {}  # chat 121: these words draw the place line anew (its time, 0x49FB as now)
		if not _stale_view.is_empty() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			# The walking menu's other words (main chat 111, DOSBox 4:10's tower after YES): AREA, LOOK, ENCAMP,
			# VIEW and a CAST that opens the spell list redraw the whole screen on the real square; SEARCH,
			# Home/End and a CAST with no spells list redraw only the place line (the old view and the text stay);
			# any other key, nothing.
			var sel_m: PartyMember = null if _party.is_empty() \
					else _party[clampi(_vm.selected, 0, _party.size() - 1)] as PartyMember
			if key in [KEY_A, KEY_V, KEY_E, KEY_L] or (key == KEY_C and sel_m != null \
					and sel_m.status == PartyMember.STATUS_OKAY and not sel_m.ready_spells().is_empty()):
				_stale_view = []
			elif key in [KEY_S, KEY_HOME, KEY_END] or (key == KEY_C and sel_m != null \
					and sel_m.status == PartyMember.STATUS_OKAY):
				_stale_line_done = true
		if _door_options != "":
			var letter := OS.get_keycode_string(key).to_upper()
			# Main chat 275, Champions (game.json menus.door_menu_lit; DOSBox, the Player's p389 save D poked to 12,1 S at
			# Neraka's prison cell 12,2: LOCKED. BASH EXIT, BASH lit): Enter took the lit BASH (through, twice); Right
			# lit EXIT and Enter stayed; Left, 4 and 6 moved the light, comma and period did nothing (lab
			# data/c275/krynn/klab/tr275 k2_o*, e*, M_*.png). Ours had Pool's rule below.
			var lit_menu := bool(GameData.game().get("menus", {}).get("door_menu_lit", false))
			if lit_menu and key in [KEY_LEFT, KEY_RIGHT, KEY_4, KEY_6, KEY_KP_4, KEY_KP_6]:
				EclVM.menu_step(_door_options.length(), -1 if key in [KEY_LEFT, KEY_4, KEY_KP_4] else 1)
			elif lit_menu and (key in [KEY_COMMA, KEY_PERIOD] or (letter.length() == 1 and letter >= "0" and letter <= "9")):
				pass
			elif lit_menu and event.is_action("ui_accept") and key != KEY_SPACE:
				var at := EclVM.menu_lit(_door_options.length())
				EclVM.menu_hl = at
				_door_choice(_door_options[at])
			elif letter.length() == 1:
				if _door_options.contains(letter):
					EclVM.menu_hl = _door_options.find(letter)    # chat 122: the shared highlight (0x2CF4B)
				_door_choice(letter)
			elif key in [KEY_COMMA, KEY_PERIOD]:
				EclVM.menu_step(_door_options.length(), -1 if key == KEY_COMMA else 1)   # chat 122 (0x2CE93 / 0x2CEB7)
			elif event.is_action("ui_accept") or key in [KEY_SPACE, KEY_ESCAPE]:
				# Chat 121 (DOSBox, 5:3's gate after FORCE THE GATE OPEN): Enter and Space leave the menu as EXIT
				# (GAME.OVR 0x1758D acts only on B, P, K; the door's tries untouched); the arrows and End do nothing.
				# Chat 123: Escape too (DOSBox with a real Escape; chat 121's lab key never pressed it).
				_door_choice("E")
			get_viewport().set_input_as_handled()
			_show()
			return
		if _vm.state == EclVM.State.MENU and key == KEY_F2 and _curse_overland_block() \
				and not ((event as InputEventKey).shift_pressed or (event as InputEventKey).ctrl_pressed \
				or (event as InputEventKey).alt_pressed):
			# Main chat 231: the quick save at Curse's overland menus (see _quick_save).
			_quick_save()
			get_viewport().set_input_as_handled()
			return
		if _vm.state == EclVM.State.MENU:
			# A menu is open: only its choices count (digits, or an item's first letter
			# as in the original when that letter is unique).
			var choice := -1
			if _vm._menu_kind == "press":
				# PRESS <ENTER>/<RETURN> TO CONTINUE after DAMAGE: any key (GetKey), the text kept.
				if (key != KEY_NONE and key not in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]) \
						or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
					_vm.choose(0)
					_after_vm()
				get_viewport().set_input_as_handled()
				_show()
				return
			if _lab_digit and key >= KEY_1 and key <= KEY_9:
				choice = key - KEY_1      # the lab's _press only (chat 123)
			elif _vm.menu_vertical and _vm._menu_kind != "who" and key in [KEY_1, KEY_7]:
				# Chat 123 (DOSBox, 1:18's plaza menu, each digit alone): the digits are the keypad's keys there too:
				# 1 is End (the next line), 7 Home (the line above, wrapping); 2-6, 8, 9 and 0 do nothing. Ours took
				# a digit as the item's number (STRIDE / DISGUISE / SNEAK at once), not the original's key (Q24).
				_list_sel = posmod(clampi(_list_sel, 0, _vm.menu.size() - 1) + (1 if key == KEY_1 else -1), _vm.menu.size())
			elif bool(GameData.game().get("menus", {}).get("arrows_move_word", false)) and not _vm.menu_vertical \
					and _vm._menu_kind != "who" and _vm.menu.size() > 1 and key in [KEY_LEFT, KEY_RIGHT]:
				# Death Knights (game.json menus arrows_move_word; Combat 216; Talonius' Pools of Darkness menucore.pas
				# MenuHorizontal, read only: with two or more words the extended Left / Right move the light, wrapping).
				# DOSBox (:90, lab combat216 f/d0, f/e0, f/e1): Kalaman's 6,10 N, CUT THROUGH? YES NO with YES lit: Right
				# lit NO and Enter took NO (the party stayed on 6,10). Ours left YES lit and Enter cut through to 6,9.
				EclVM.menu_step(_vm.menu.size(), -1 if key == KEY_LEFT else 1)
			elif _menu_arrows_light() and not _vm.menu_vertical and _vm._menu_kind != "who" and _vm.menu.size() > 1 \
					and key in [KEY_LEFT, KEY_RIGHT, KEY_4, KEY_6, KEY_KP_4, KEY_KP_6, KEY_COMMA, KEY_PERIOD]:
				# Main chat 260, Silver Blades (game.json menus arrows_light; Talonius' Silver Blades menucore.pas
				# MenuHorizontal, read only): with two or more words Left / Right and 4 / 6 move the light, wrapping, and
				# comma and period do nothing. DOSBox, save A to Priam's teleporter (ECL1.16 3,0 E, DO YOU STEP THROUGH?
				# YES NO, YES lit): Right lit NO, comma left it, 4 YES, 6 NO, Enter with NO lit stayed (data/c260/st260).
				if key not in [KEY_COMMA, KEY_PERIOD]:
					EclVM.menu_step(_vm.menu.size(), -1 if key in [KEY_LEFT, KEY_4, KEY_KP_4] else 1)
			elif bool(GameData.game().get("menus", {}).get("digit_lights_word", false)) and not _vm.menu_vertical \
					and _vm._menu_kind != "who" and ((key >= KEY_0 and key <= KEY_9) or (key >= KEY_KP_0 and key <= KEY_KP_9)):
				# Main chat 281, Silver Blades (Talonius' Silver Blades menucore.pas MenuHorizontal and eclmenu.pas
				# MenuHorizontalCharacterSelect, read only): a typed digit lights the word it starts, then 1-9 come back
				# as the keypad's keys and move the lit member (8 Up the one before, 2 Down the next, any other the
				# first); only 0 takes its word. Enter then takes the lit word. DOSBox, save G at the Mines' lift (MOVE TO
				# WHICH LEVEL?, SURFACE lit): 1 lit the word 1, GARRET stayed lit, Enter went to level 1 (lab
				# data/c281/st281/op/L1-L8). Ours took 1 as End (the next member) and Enter took SURFACE.
				var d := (key - KEY_0) if key <= KEY_9 else (key - KEY_KP_0)
				var hit := -1
				for i in _vm.menu.size():
					if String(_vm.menu[i]).strip_edges().begins_with(str(d)):
						hit = i
				if hit >= 0:
					EclVM.menu_hl = hit
				if d == 0:
					choice = hit
				elif not _party.is_empty():
					var at := clampi(_vm.selected, 0, _party.size() - 1)
					if d == 8:
						_vm.selected = posmod(at - 1, _party.size())
					elif d == 2:
						_vm.selected = posmod(at + 1, _party.size())
					else:
						_vm.selected = 0
					_vm.list_lit = _vm.selected
			elif bool(GameData.game().get("menus", {}).get("press_steps_member", false)) and not _vm.menu_vertical \
					and _press_steps_here() and _vm._menu_kind not in ["who", "yes_no"] and not _party.is_empty() \
					and (key in [KEY_UP, KEY_DOWN] or (_vm.menu.size() == 1 and key in [KEY_LEFT, KEY_RIGHT])):
				# Death Knights (game.json menus press_steps_member; Combat 213; Talonius' Pools of Darkness eclvm.pas
				# EclContinuePrompt and EclHMenu run MenuHorizontalCharacterSelect, EclYesNo YesNoMenu, read only): at a
				# script's PRESS BUTTON OR ENTER TO CONTINUE and its menus Up lights the member before, Down the next, the
				# prompt kept; YES NO leaves the light. DOSBox (:90, lab combat213): 9,4's A PLAIN HOME., BOO BEGONE lit, Up
				# BAND AIDA, Up AXEL GREASE, Down, Down BOO again (o_u4-o_u8); the bank's YES NO, Up and Down kept BOO
				# (o_u1-o_u3); the inn's GODS SPEED YOU BACK. had moved MOONSHINE to BOO with Right then Up (o_i1, o_r1):
				# Right left it. Ours lit the first.
				if key in [KEY_UP, KEY_DOWN]:
					var at := clampi(_vm.selected, 0, _party.size() - 1)
					var drawn := _vm.list_lit if _vm.list_lit >= 0 else at
					_vm.selected = posmod(at + (1 if key == KEY_DOWN else -1), _party.size())
					_vm.list_lit = _vm.selected
					if EclScript.rule("press_step_two_rows"):
						# Pools (Combat 288, *seen*: pdlab combat288 `T_ge` k03-k17, Manshoon's Tower's gelt, ECL1.48 0x8C4B's
						# LOAD_CHAR loop leaves NESSA picked under HALDOR's lit list; Up at FROM NOWHERE YOU FEEL A PAINFUL GAZE.'s
						# PRESS BUTTON lit ALWYN and HALDOR stayed white, through the script's end and the next step; Talonius'
						# Pools eclmenu.pas MenuHorizontalCharacterSelect, read only: DisplayRoster(current, False),
						# SelectPrevNextChar, DisplayRoster(current, True): only those two rows are drawn). As the walking
						# menu's (main chat 318).
						var stale := _stale_lit
						if drawn != at:
							stale = drawn
						if stale == at or stale == _vm.selected:
							stale = -1
						_stale_lit = stale
						_stale_press = stale >= 0
						_stale_list_at = _vm.list_lit
			elif bool(GameData.game().get("menus", {}).get("press_steps_member", false)) \
					and String(GameData.game().get("menus", {}).get("press_steps_cell", "")) != "" and not _vm.menu_vertical \
					and _vm._menu_kind != "who" and not _party.is_empty() \
					and key in MENU_FIRST_MEMBER_KEYS + [KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1]:
				# Death Knights (Combat 234; Talonius' Pools eclmenu.pas MenuHorizontalCharacterSelect, read only: off its
				# flag the extended key is no menu key, so the menu waits): with the step cell off (or on the map of the
				# lands), or a YES NO, the extended keys do nothing; the lit member stays. DOSBox (lab combat234,
				# [4CF7] 0 in Dargaard Keep): the maid's TALK TO MAID LEAVE (ECL3.96 0x8D0C), Up twice, MOONSHINE kept
				# (f/gi3, gi4); the welded door's PRESS, Up Down End Home kept her (gn0-gn6). Ours lit the first (Pool's).
				pass
			elif _menu_arrows_light() and not _vm.menu_vertical and _vm._menu_kind != "who" and not _party.is_empty() \
					and key in MENU_FIRST_MEMBER_KEYS + [KEY_HOME, KEY_END]:
				# Main chat 260, Silver Blades (Talonius' Silver Blades eclmenu.pas MenuHorizontalCharacterSelect and
				# viewchar.pas SelectPrevNextChar, read only): an extended key the menu hands back moves the lit member: Up
				# the one before (the first: the last), Down the next (the last: the first), any other the first. DOSBox at
				# the teleporter (3,0 E): Down lit DURGIN, Down ALWYN, End GARRET, Home GARRET (data/c260/st260/op/u_*).
				# Pool's rule below is the other way round (Home / End step, the arrows light the first).
				var at := clampi(_vm.selected, 0, _party.size() - 1)
				if key == KEY_UP:
					_vm.selected = posmod(at - 1, _party.size())
				elif key == KEY_DOWN:
					_vm.selected = posmod(at + 1, _party.size())
				else:
					_vm.selected = 0
				_vm.list_lit = _vm.selected
			elif not _vm.menu_vertical and _vm._menu_kind != "who" and not _party.is_empty() \
					and key in [KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1, KEY_7, KEY_1]:
				# Chat 123 (GAME.OVR 0x8B57: a script's horizontal menu hands the extended keys to the walking screen's
				# handler 0x85:0x52; 0x2CF60 makes the digits keypad keys first): Home / End (7 / 1) move the selected
				# member, as on the walking screen (DOSBox: 7:23's YES / NO; 6:1's BUY PASS, End twice: ROB 0 robs the
				# third member). Ours did nothing (the first member robbed).
				_vm.selected = posmod(clampi(_vm.selected, 0, _party.size() - 1) \
					+ (1 if key in [KEY_END, KEY_KP_1, KEY_1] else -1), _party.size())
				_vm.list_lit = _vm.selected   # chat 128: the move redraws the list (DOSBox, 3:0's IGNORE GRAB)
			elif not _vm.menu_vertical and _vm._menu_kind != "who" and not _party.is_empty() \
					and (key in MENU_FIRST_MEMBER_KEYS or (key >= KEY_2 and key <= KEY_9) or (key >= KEY_KP_2 and key <= KEY_KP_9) \
					or (key >= KEY_F1 and key <= KEY_F10 and _ext_first_member_key(event as InputEventKey))):
				# Main chat 160 (DOSBox, 2:20's COMBAT WAIT FLEE PARLAY from check 84's start: End End then Down, Right, Up,
				# Left, 2, 3, 5 or 8; 6:1's BUY PASS: 4, 6, 9, PgDn, Del; 0 leaves it): any other extended key the menu hands
				# back (the arrows, the editing keys, and the digits 2-9 as keypad keys) lights the first member; only Home / End step it (Talonius' Pool v1.3 reads so: its member step takes the
				# first for anything but Home / End). Ours left the light where it was, so a script acting on the lit
				# member (6:1's BUY PASS robs it) could take another member.
				_vm.selected = 0
				_vm.list_lit = 0
			elif key >= KEY_0 and key <= KEY_9 and _vm._menu_kind != "who":
				pass
			elif _vm._menu_kind == "who":
				# WHO (lab, chat 22, New Phlan's inn): "WHO WILL PAY?" SELECT on row 24; Home/End
				# move the white member on the party list, Enter (or SELECT's S) takes them.
				# Up/Down too (P33, Jeremy 2026-11-14: both pairs in every list).
				# Chat 123 (DOSBox, 1:18's CHALLENGE, WHO WILL CHALLENGE THE BUCCANEER?): 1 / 7 move it as End / Home (the
				# keypad's); Space, ',' and '.' do nothing (ours took Space as SELECT).
				# Main chat 163 (the Lead's (b) + (c), 2026-11-28; DOSBox at 3:0's tavern from s46sp4, WHO WILL GAMBLE?;
				# Talonius' Pool v1.3 reads so): a WHO with no EXIT takes Escape as "no one": the member un-lights and the
				# question stays. Home then lights the last member (DOSBox: End lit BAKSHI, Escape no one, Home PHINEAS;
				# check 619); End lights the first (ours' choice, see below). With no one lit SELECT / Enter do nothing here: the original leaves with no member
				# and reads a nil record (its bug #28, docs/original-bugs.md, not reproduced), and its End from none
				# follows the same nil record. Ours did nothing on Escape.
				# Pools (ecl.json who_esc_takes_lit, who_up_down_only; main chat 341, *seen* twice: pdlab
				# g341/pd/ar1_H_ta341 k08-k09 and ar3_H_ta341 k05-k12, the palace's objects of power (ECL1.73, SEARCH on) and
				# REDISTRIBUTE: Esc at WHO WILL HOLD BANE'S TALISMAN? gave it to the lit HALDOR and asked the ring's WHO; End
				# left HALDOR lit; Talonius' Pools charhlp.pas SelectChar, read only: Esc ends the pick, cleared only when
				# EXIT is offered, and only Up / Down step the member): Esc takes the lit member, Home / End do nothing.
				# Silver Blades (ecl.json who_esc_ignored, who_up_down_only; main chat 342, *seen* twice: olab
				# c340/st310/whoesc3 k34-k37 and whoesc4 k34-k41, ECL2.65 0x9CFD WHO WILL DISARM THE TRAP?: End End and
				# Esc left GARRET lit and the question up; Down lit DURGIN, Esc kept him, Up / Home as seen, Enter took
				# DURGIN; Talonius' Silver menucore.pas MenuHorizontal, read only: Escape comes back as no key, so
				# SelectChar with no EXIT goes on asking): Esc does nothing, Home / End do nothing.
				var none := _list_sel < 0
				var esc_takes := EclScript.rule("who_esc_takes_lit")
				if key == KEY_ESCAPE and esc_takes:
					if not none:
						choice = clampi(_list_sel, 0, _vm.menu.size() - 1)
				elif key == KEY_ESCAPE and EclScript.rule("who_esc_ignored"):
					pass
				elif key == KEY_ESCAPE:
					_list_sel = -1
				elif EclScript.rule("who_up_down_only") and key in [KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1, KEY_7, KEY_1]:
					pass
				elif key in [KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1, KEY_7, KEY_1, KEY_UP, KEY_DOWN]:
					var fwd := key in [KEY_END, KEY_KP_1, KEY_1, KEY_DOWN]
					if none:
						_list_sel = 0 if fwd else _vm.menu.size() - 1
					else:
						_list_sel = posmod(clampi(_list_sel, 0, _vm.menu.size() - 1) + (1 if fwd else -1), _vm.menu.size())
				elif ((event.is_action("ui_accept") and key != KEY_SPACE) or key == KEY_S) and not none:
					choice = clampi(_list_sel, 0, _vm.menu.size() - 1)
			elif _vm.menu_vertical:
				# A vertical menu (lab, chat 13): Home and End move the highlight up and down,
				# wrapping round; Enter takes it. Letters and the left/right arrows do nothing.
				# Up/Down too (P33, Jeremy 2026-11-14: both pairs in every list).
				if key in [KEY_HOME, KEY_END, KEY_UP, KEY_DOWN]:
					_list_sel = posmod(clampi(_list_sel, 0, _vm.menu.size() - 1) + (1 if key in [KEY_END, KEY_DOWN] else -1), _vm.menu.size())
				elif event.is_action("ui_accept") or key == KEY_ESCAPE \
						or (key == KEY_S and String(GameData.game().get("menus", {}).get("vertical_select", "")) != ""):
					# Chat 123 (DOSBox, 1:18's plaza with a real Escape: End then Escape took DISGUISE, 0x4A35 = 1):
					# Escape takes the lit line as Enter does; ours did nothing. Silver Blades: S, SELECT's key (main
					# chat 262; the rebuild's MenuHorizontal, not seen).
					choice = clampi(_list_sel, 0, _vm.menu.size() - 1)
			elif key in [KEY_COMMA, KEY_PERIOD]:
				# Chat 122 (GAME.OVR 0x2CE93 / 0x2CEB7): ',' and '.' move the highlight left and right, wrapping; with
				# Enter taken only by a one-word menu (Q24) they change no choice.
				EclVM.menu_step(_vm.menu.size(), -1 if key == KEY_COMMA else 1)
			elif key >= KEY_A and key <= KEY_Z:
				var letter := OS.get_keycode_string(key).to_upper()
				var hits := []
				for i in _vm.menu.size():
					if String(_vm.menu[i]).strip_edges().to_upper().begins_with(letter):
						hits.append(i)
				if hits.size() == 1:
					choice = hits[0]
			elif _vm.menu.size() == 1 and event.is_action("ui_accept") and key != KEY_SPACE:
				# (Chat 122, DOSBox: 7:23's sign, PRESS BUTTON OR <RETURN> TO CONTINUE: Space does nothing there.)
				# A script's horizontal menu (MENU_HORIZONTAL, PARLAY, ENCOUNTER_MENU) takes Enter only
				# when it has one choice (PRESS <RETURN>), as the original (Jeremy, Q24, 2026-11-18):
				# GAME.OVR's menu routine 0x8B57 takes 0x0D only when its argument [bp+8] is set,
				# MENU_HORIZONTAL (0x1E5A) sets it for one choice, PARLAY (0x3311) and ENCOUNTER_MENU
				# (0x2F18) never. With two or more choices only the letters (and the mouse) choose;
				# Enter and the arrows do nothing.
				choice = 0
			elif _vm.menu.size() > 1 and (_vm._menu_kind in ["", "encounter", "yes_no"] or (_vm._menu_kind == "parlay" \
					and bool(GameData.game().get("menus", {}).get("parlay_enter_takes_lit", false)))) \
					and event.is_action("ui_accept") and key != KEY_SPACE \
					and bool(GameData.game().get("menus", {}).get("enter_takes_lit", false)):
				# Champions' PARLAY too (main chat 323, DOSBox twice, Throtl Temple's cleric at 8,7: MEEK lit, Enter took it,
				# THE CLERIC LETS YOU GO.; Left Left lit SLY, Enter: THE CLERIC NODS ...; lab krynn/klab/tr323 b2s, b2l):
				# game.json menus.parlay_enter_takes_lit. Curse's and Silver's PARLAY don't (Talonius' eclvm.pas EclParlay
				# passes enterOk False, read only).
				# Curse (main chat 192, DOSBox three times at Yulash's edge, ENTER CITY JOURNEY ON CAMP SEARCH AREA: Enter
				# took ENTER CITY; after '.', JOURNEY ON): a script's MENU_HORIZONTAL of several words takes Enter as its
				# lit word (game.json menus.enter_takes_lit; Talonius' Curse rebuild ignores it there: not the GOG game's).
				# The encounter menu too (main chat 201, DOSBox twice, the ruins' rakshasa at 9,6: COMBAT WAIT FLEE PARLAY,
				# COMBAT lit, Enter started the fight after three waits; ours ignored it; lab ck129, ck130).
				# Death Knights' YES_NO too (Combat 212, DOSBox: the commander's WILL YOU HELP? YES NO, Enter took YES, lab
				# combat212 o_b1.png, o_b2.png).
				choice = EclVM.menu_lit(_vm.menu.size())
			if choice >= 0 and choice < _vm.menu.size():
				if _vm._menu_kind != "who" and not _vm.menu_vertical:
					EclVM.menu_hl = choice   # chat 122: the shared highlight stays on the word taken (0x2CF4B)
				# A script's horizontal menu (YES / NO) leaves the box as it is: the script's next ops
				# decide (chat 51, DOSBox: NO at Kuto's Well, 8:29 0xAF71, then EXIT, keeps the question;
				# the rowboat's NO clears it with its own PRINT_CLEAR " ", 7:26 0xAD47). Only the menu's
				# options line goes. The other menus clear the box, as before. Main chat 197 (DOSBox, Curse's ruins at 9,6:
				# PARLAY from the rakshasa's COMBAT WAIT FLEE PARLAY keeps "A RAKSHASA RESIDES HERE IN SPLENDOR" over HAUGHTY
				# SLY NICE MEEK ABUSIVE; check 729): the encounter menu and PARLAY leave it too (Talonius' Pool v1.3 and Curse
				# eclvm.pas EclEncounter, EclParlay, read only: neither clears the window).
				# Death Knights' YES_NO too (Combat 212, DOSBox: ECL1.36 11,3's STAIRS. GO UP INTO THE TOWER? stays after
				# YES, lab combat212 o_w16.png; Talonius' Pools eclvm.pas EclYesNo, read only, clears the bottom line only).
				if _vm._menu_kind in ["", "encounter", "parlay", "yes_no"] and not _vm.menu_vertical:
					_message.text = _vm.text
				else:
					_message.text = ""
				if dev_choice_hook.is_valid():
					dev_choice_hook.call(choice)
				_vm.choose(choice)
				_after_vm()
			get_viewport().set_input_as_handled()
			_show()
			return
		# A key on the walking menu: the member selected now is the player's own (GAME.OVR 0x40E3 keeps it
		# in 0x4436; a script's LOAD_CHAR is undone from it at EXIT or PROGRAM: ecl_vm.gd, Combat Chat 18).
		_vm.walk_selected = _vm.selected
		if not (key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_COMMA, KEY_PERIOD, KEY_A, KEY_S] \
				or event.is_action("ui_up") or event.is_action("ui_down") or event.is_action("ui_left") \
				or event.is_action("ui_right") or _move_key_keeps_list(event as InputEventKey, key)):
			# Main chat 222 (Talonius' Curse explore.pas, read only): the walking loop redraws the party list for Home /
			# End, the other screens and the first-member keys, not for a move or a turn (rule exit_keeps_list). Main
			# chat 238: nor for AREA or SEARCH (MapMainMenu; DOSBox, check 1165: FAELAR, lit by the sinkhole's damage,
			# stays lit through AREA twice; ours lit DURGIN).
			_vm.after_lit = -1
			_stale_lit = -1
			_stale_press = false
		var walk_words := _walk_words()
		if key in [KEY_COMMA, KEY_PERIOD] and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] \
				and not _move_game():
			# Chat 122 (DOSBox, 5:3: ',' and '.' move the walking menu's lit word, wrapping; Enter and Space do nothing).
			EclVM.menu_step(walk_words.size(), -1 if key == KEY_COMMA else 1)
			get_viewport().set_input_as_handled()
			_show()
			return
		if event is InputEventKey and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			var w := walk_words.find(OS.get_keycode_string(key).to_upper().left(1)) if OS.get_keycode_string(key).length() == 1 else -1
			if w >= 0:
				EclVM.menu_hl = w      # chat 122: a word taken by its letter stays lit (0x2CF4B; DOSBox: after SEARCH, SEARCH)
		if (_move_game() or _kov()) and event is InputEventKey and _door_options == "" and not _vm.on_overland \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and _move_menu_key(event as InputEventKey, key):
			get_viewport().set_input_as_handled()
			_show()
			return
		if (key == KEY_HOME or key == KEY_END) and not _party.is_empty():
			# Home/End move the selected character up and down the party (lab, chat 11).
			_vm.selected = posmod(clampi(_vm.selected, 0, _party.size() - 1) + (1 if key == KEY_END else -1), _party.size())
			_vm.walk_selected = _vm.selected
			get_viewport().set_input_as_handled()
			_show()
			return
		if (key in WALK_FIRST_MEMBER_KEYS or (key >= KEY_F1 and key <= KEY_F10 and _ext_first_member_key(event as InputEventKey))) \
				and event is InputEventKey and not _party.is_empty() \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and _door_options == "":
			# Main chat 160 (DOSBox; Talonius' Pool v1.3 reads the same: the walking loop hands every extended key but the
			# arrows to its member step, which takes the first member for anything but Home / End). Chat 122 had seen
			# "3, 5, 9 and 0 nothing" with the first member lit. Ours did nothing.
			_vm.selected = 0
			_vm.walk_selected = 0
			get_viewport().set_input_as_handled()
			_show()
			return
		if not lab_keys and key in LAB_KEYS:
			return    # a test key: nothing in a release build (lab_keys)
		if key == KEY_F2:
			_quick_save()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_F3:
			_quick_load()
		elif key == KEY_V:
			if bool(GameData.game().get("menus", {}).get("walk_light_kept", false)):
				# Death Knights (Combat 235, DOSBox Dargaard Keep, lab combat234 f/go5: MOONSHINE's VIEW left by E, VIEW lit
				# again; ours lit ENCAMP, the place of her page's EXIT): the walking loop's own light across VIEW too
				# (_on_walk_view_closed; Talonius' Pools explore.pas MapMainMenu's savedSel, read only).
				_walk_light_at_camp = EclVM.menu_hl
			EclVM.menu_first("walk_view")
			for m in _party:
				m.recalculate(_types)
			# VIEW, ENCAMP and CAST redraw the whole screen on the way back: the text box is empty
			# (main chat 116, DOSBox 4:10: after the fumes' DAMAGE. and after 1,12's tower text; AREA keeps it).
			_message.text = ""
			_sync_shell()
			_walk_view_open = true
			_sheet.open(_party, "PARTY", clampi(_vm.selected, 0, maxi(_party.size() - 1, 0)), false, 2)
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_B:
			for m in _party:
				m.recalculate(_types)
			var map: GeoMap = _maps[_map_index].map
			var script: EclScript = null
			var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % maxi(_vm_file, 1)))
			if ecl and ecl.blocks.has(_vm_block):
				script = EclScript.decode(ecl.blocks[_vm_block])
			_combat.open_test(_game_path, map, _pos.x, _pos.y, int(_facing), _party, maxi(_vm_file, 1), script)
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_M and (event as InputEventKey).shift_pressed and lab_keys:
			_sheet.open(_all_monsters(), "MONSTERS")    # developer aid
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_M and _automap.enabled and not (event as InputEventKey).alt_pressed:
			# Alt+M is the original's combat MAGIC key, never the map (Methods 3). Plain M is no
			# key on the original's adventure menu (lab, chat 22).
			_automap.mini_open = not _automap.mini_open
			_automap.full_open = false
			_automap.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_ESCAPE and _automap.full_open:
			_automap.full_open = false
			_automap.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_ESCAPE and _msg_log_keys(event as InputEventKey) and not _busy \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and _door_options == "":
			# P178 (QoL, Jeremy 2026-12-11 09:40): Esc opens SETTINGS in the game (sound and volume first). The original's
			# walking screen takes no Esc (main chat 162 at Pool's 2:20; main chat 245, Curse: DOSBox, data/c245/p178).
			_open_settings()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_H and _msg_log_keys(event as InputEventKey) and not _busy \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and _door_options == "":
			# P58 (QoL, Jeremy's Q43, 2026-11-28): H opens the message log (Esc too until P178 gave Esc to SETTINGS).
			if _msg_screen == null:
				_msg_screen = MessageScreen.new()
				add_child(_msg_screen)
			_msg_screen.open(_msg_log)
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_K and _msg_log_keys(event as InputEventKey) and not _busy \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and _door_options == "":
			# The Conveniences (main chat 201; Jeremy, ideas Decisions 2026-12-05 07:47): K is no key on either game's
			# walking screen. Not in a lab run (_msg_log_keys). Since Jeremy's 2026-12-11 16:45 the switches are in
			# SETTINGS, and K opens SETTINGS too (a shortcut kept for now, to be retired later).
			_open_settings()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_Q and QuestScreen.on() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			# The quest log (combat lane, C11-4): Q is no key on the original's adventure menu.
			if _quest_screen == null:
				_quest_screen = QuestScreen.new()
				add_child(_quest_screen)
			_quest_screen.open(quest_view())
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_F and _automap.enabled and not _vm.on_overland \
				and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
			_automap.full_open = not _automap.full_open
			_automap.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_N:
			var night := GameClock.hour(_vm) >= 14
			GameClock.set_time(_vm, 8 if night else 20, 0)
		elif key == KEY_O:
			_dungeon.show_slots = not _dungeon.show_slots
		elif key == KEY_F9:
			_capture()
			return
		elif key == KEY_F12:
			_dev_view = not _dev_view
			CombatScreen.dev_view = _dev_view
		elif key == KEY_A:
			if not _vm.on_overland and _vm.read_byte(NO_COORDINATES) != 0:
				# Where the place line shows no square (0x49FB set: Valjevo's castle, the pyramid,
				# Sokal Keep...) the original's AREA prints NOT HERE on row 24 and opens no map
				# (GAME.OVR 0x170B3: "Not Here", colour 14); chat 61, DOSBox with 0x49FB = 1. Chat 124: START.EXE
				# 0x709:0xD68 clears row 24, prints it, waits a script DELAY (game speed x 225 ms, 0x709:0xDBE) and
				# clears it again (DOSBox, 5:4 at speed 4: yellow, gone within 0.9 s); ours showed it white for 1.5 s.
				_note_24_wait("NOT HERE")
			else:
				_area_view = not _area_view
				_area_on_at = [_vm.redraw_calls, _map_index]
				# Main chat 238 (DOSBox twice, check 1165: Yulash's 11,0, YOU SEE BEFORE THE PIT with its picture,
				# then Enter, AREA, AREA): closing the map draws the 3D view from the map, the script's picture
				# gone and its text kept, as a turn does (P125). Ours brought the picture back. Opening it draws the
				# map over the picture (main chat 246: the picture no longer up, see _draw_screen's view).
				_event_image = null
		elif key == KEY_E:
			_message.text = ""    # as VIEW's (chat 116)
			_make_camp()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_F4:
			_dump_script()
			return
		elif key == KEY_S:
			# SEARCH: the original's search mode, which the scripts read (more random
			# encounters, hidden things found).
			# Lab (chat 22, save J): the place line says SEARCH at once, and loses it on the
			# second press; the clock doesn't move.
			_searching = not _searching
			_vm.write_byte(SEARCH_FLAG, 1 if _searching else 0)
			get_viewport().set_input_as_handled()
			_show()
			return
		elif key == KEY_C:
			# CAST: the selected member's spells in memory (camp's CAST page), or "<NAME> HAS NO
			# SPELLS MEMORIZED" for a moment (lab, chat 22).
			# In a 3D area only for a selected member whose status is OKAY: else the key does nothing
			# (GAME.OVR 0x170FC tests record +0x10C of the selected member, DS 0x5D92; chat 61, from
			# the code; the wilderness's own menu routine not read).
			var sel_ok: bool = not _party.is_empty() and (_vm.on_overland \
					or (_party[clampi(_vm.selected, 0, _party.size() - 1)] as PartyMember).status == 0)
			if _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] and sel_ok:
				# As VIEW's: the box is empty after, HAS NO SPELLS MEMORIZED's moment too (chat 116, DOSBox 4:10).
				_message.text = ""
				if bool(GameData.game().get("menus", {}).get("walk_light_kept", false)):
					# Death Knights (Combat 223, DOSBox lab combat223 f/cw4: CAST's list left by Esc, CAST lit again; ours
					# lit AREA): the walking loop's own light across the CAST too (_on_camp_closed).
					_walk_light_at_camp = EclVM.menu_hl
				EclVM.menu_first("walk_cast")
				for m in _party:
					m.recalculate(_types)
				var menu: Array = _walk_menu_words()
				_camp.spells = SpellTable.shared(_game_path)
				_sync_shell()
				# HAS NO SPELLS MEMORIZED redraws only the place line: a picture or figure stays (chat 116, DOSBox
				# 2:20's rope booth after a wrong word, PICTURE 9); a CAST that opens the spell list drops it.
				_cast_keeps_view = (_party[clampi(_vm.selected, 0, _party.size() - 1)] as PartyMember).ready_spells().is_empty()
				_camp.open_cast(_party, clampi(_vm.selected, 0, _party.size() - 1), menu)
				_dev_reseed([_camp._rng2])
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_L:
			# LOOK: searches the square you stand on once.
			if _vm.ecl != null and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
				_rider_step()     # chat 120: LOOK redraws the wilderness's view
				if bool(GameData.game().get("look_line_before_time", false)) and not _vm.on_overland:
					# Main chat 276, Champions (DOSBox, the Player's p418 saves): LOOK draws the place line with the
					# time before its own ten minutes, and the line stays until the next redraw (D, 7,1 N: 20:34 after
					# LOOK, 20:44 after a second, 20:54 after a turn; F, 4,6: 20:42 at the passage's YES NO and after
					# NO). Pool's shows the new time at once (P67).
					_vm.place_drawn = {"hide": _vm.read_byte(NO_COORDINATES), "at": [_pos.x, _pos.y, _facing],
						"time": GameClock.text(_vm)}
				_pass_time(GameClock.TEN_MINUTES, 1)
				_vm.write_byte(SEARCH_FLAG, 1)
				_sync_position_to_vm(_facing)
				_vm.clear_output()
				# The original's LOOK redraws the screen: the text box is emptied even when the square's script
				# prints nothing (main chat 111, DOSBox: 2:20's storage room, 4:10's tower after DO YOU LEAVE? YES).
				_message.text = ""
				# GAME.OVR 0x4136-0x416D: the flag is 1 for the whole of the square's script, menus and
				# texts too, and goes back to SEARCH's bit when it ends (chat 63: 4:21's elf skeleton
				# tests it after a PRESS RETURN: the pouch's scroll; ours put it back at the first stop).
				_look_flag_after = 1 if _searching else 0
				if bool(GameData.game().get("menus", {}).get("look_keeps_light", false)):
					# Pools (Combat 266, *seen*: pdlab c266as3 and as5 k05, k11, the palace's LOOK, the objects of power's
					# REDISTRIBUTE USE EXIT, EXIT: LOOK stays lit; ours lit CAST, EXIT's place; Talonius' Pools eclvm.pas,
					# read only: the walking loop puts its own choice back before the menu): the walking light as it was.
					_look_light = EclVM.menu_hl
				_deferred_then_arrive = _deferred_arrival
				_vm.walk_menu_next = true   # chat 117 (DOSBox, 2:9's bugbears after LOOK): the walking menu stays on row 24
				_vm.start(1)
				_after_vm()
				# P67 (chat 35, DOSBox 7:17 6,14: L on a square with nothing shows nothing new
				# and the place line's clock moves 10 minutes at once): redraw it now, not at
				# the next step.
				if _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
					_show()
			get_viewport().set_input_as_handled()
			return
		elif key == KEY_G:
			_goto.text = ""
			_goto.visible = true
			_goto.grab_focus()
			get_viewport().set_input_as_handled()
			return
		elif _kov() and (event.is_action("ui_up") or event.is_action("ui_right") \
				or event.is_action("ui_down") or event.is_action("ui_left")):
			if _move_mode and _kov_from.x < 0:
				var dirs := ["ui_up", "ui_right", "ui_down", "ui_left"]
				for d in 4:
					if event.is_action(dirs[d]):
						_kov_step(d * 2)
						break
		elif _vm.on_overland and (event.is_action("ui_up") or event.is_action("ui_right") \
				or event.is_action("ui_down") or event.is_action("ui_left")):
			# The wilderness: each arrow steps that way (the original has no turning here).
			var dirs := ["ui_up", "ui_right", "ui_down", "ui_left"]
			for d in 4:
				if event.is_action(dirs[d]):
					_try_move(d)
					break
		elif event.is_action("ui_up"):
			var was := _pos
			_try_move(_facing)
			if _pos != was:
				_redraw_hold(_walk_hold("step", REDRAW_STEP_MS))
		elif event.is_action("ui_down"):
			# Down turns the party round where it stands (GAME.OVR 0x17187: scan code 0x50, the facing
			# + 4 of 8, the wall ahead read again, no sound); chat 61 in DOSBox: 2:20 3,4 E, Down, 3,4 W.
			# Ours had stepped backwards.
			_facing = ((_facing + 2) % 4) as DungeonView.Dir
			_write_wall_ahead()
			_vm.sprite_id = -1
			_event_image = null     # P125: a turn redraws the 3D view (below)
			_redraw_hold(_walk_hold("turn", REDRAW_TURN_MS))
		elif event.is_action("ui_left") or event.is_action("ui_right"):
			# A turn redraws the view from the map, as a step does: a figure an encounter left
			# standing (THE MONSTERS FLEE, a parley's end) is gone (P38; the original draws a
			# figure only on the script's SPRITE commands). A script's picture goes too, its last text stays (P125, main
			# chat 145, DOSBox: 4:2 2,15, the chained man's LEAVE: his portrait and WHAT DO YOU DO WITH THE MAN? stay over
			# the walking menu, as ours; a turn shows the room, the text still there; a step clears both). Ours kept the
			# portrait through turns.
			_facing = ((_facing + (3 if event.is_action("ui_left") else 1)) % 4) as DungeonView.Dir
			_write_wall_ahead()   # GAME.OVR 0x171AE / 0x171F5 (chat 61)
			_vm.sprite_id = -1
			_event_image = null
			Speaker.play(Speaker.STEP)    # GAME.OVR 0x171DF / 0x17224 (Combat's sound)
			_redraw_hold(_walk_hold("turn", REDRAW_TURN_MS))
		else:
			return
	elif _mode == Mode.MAPS and event.is_action("ui_accept"):
		_mode = Mode.WALK
	elif event.is_action("ui_right"):
		_step(1)
	elif event.is_action("ui_left"):
		_step(-1)
	elif event.is_action("ui_down") and _mode == Mode.PICTURES:
		_jump_file(1)
	elif event.is_action("ui_up") and _mode == Mode.PICTURES:
		_jump_file(-1)
	else:
		return
	get_viewport().set_input_as_handled()
	_show()


func _step(delta: int) -> void:
	if _mode == Mode.PICTURES and not _pictures.is_empty():
		_pic_index = (_pic_index + delta + _pictures.size()) % _pictures.size()
	elif _mode == Mode.MAPS and not _maps.is_empty():
		_map_index = (_map_index + delta + _maps.size()) % _maps.size()


func _jump_file(step: int) -> void:
	if _pictures.is_empty():
		return
	# Indices where each file's pictures begin.
	var starts: Array[int] = []
	for i in _pictures.size():
		if i == 0 or _pictures[i].file != _pictures[i - 1].file:
			starts.append(i)
	var current := 0
	for k in starts.size():
		if starts[k] <= _pic_index:
			current = k
	_pic_index = starts[(current + step + starts.size()) % starts.size()]


var _font_glyphs := PackedByteArray()
var _blank_at := []    # where the party stood when the view went blank after a rune page (EclVM.view_blank)
## A script that moves or turns the party by writing its cells (0xC04B-0xC04D) with no redraw after (no CALL 0x2C90,
## NEW_ECL, area load, PICTURE or COMBAT) leaves the original's view and place line on the old square until the party
## acts (main chat 110, DOSBox: 4:10's tower, DO YOU LEAVE? YES writes 14,6 W and exits: 15,6 S and the tower door stay
## up; a turn then shows 14,6 S, a step goes on from 14,6). _stale_view: [square, facing] still shown; _stale_at:
## [square, facing, map] the party really has, which ends it once it changes.
var _stale_view := []
var _stale_at := []
var _stale_line_done := false   # the place line already shows the real square (SEARCH, Home/End: main chat 111)
## Main chat 308 (pdlab, Pools' Phlan 0,5 W into block 17, frame w17 k82, two looks; Talonius' Pools and Pool v1.3
## eclvm.pas GameLoop and mapview.pas, read only): after the on-move script the walking loop runs ResolveMovement and
## DisplayMapView, which draws the 3D view at the party's square and not the place line: a move by the on-move script
## shows its square's view under the old line.
var _stale_view_done := false
## Silver Blades: the status cells as the place line showed them when the script's move began (main chat 278, DOSBox,
## ECL1.32's old red dragon at zone 9's 7,15: the step script's CALL printed 43,34 N, the step then counted 4AFE down
## to 33 and the event's script moved the party to 13,12 with no redraw: the page keeps "43,34 N"; ours showed the
## live 43,33). [] in the other games (see _status_shown_now).
var _stale_status := []
## Pools (rule init_turn_keeps_line; main chat 336, *seen* twice in one run: pdlab g336/pd/fz3_H_ckh, the finale in
## block 75's init: ECL1.75 0x8B53 writes 3 into [0011], k65 still "S"; 0x8E10 writes 1, k83-k95 still "W"; each
## shows the new facing only after the next fight, k103; Talonius' Pools eclmenu.pas WriteGbvm, read only: the facing
## and the picture's dirty flag, no place line): a turn written by an area's init leaves the place line's facing as
## it was until the view is redrawn, a fight, or the init's end. The view itself follows the init (an init's move or
## turn is drawn, see _adopt_position_from_vm). [facing shown, [square, facing, map] it holds for]; [] when none.
var _init_line_facing := []
## Chat 119 (DOSBox, 4:2 4,0 N north through the map's edge into Podol Plaza at 4,15 N, and back south): a step through
## the edge draws the new area's view but not the place line, which keeps the square left and the time as they stood
## ("4,0 N 10:56") through the arrival's on-move menu (THE PLAZA AHEAD ..., after the choice too) until a step, a turn
## or a walking-menu word redraws it (SEARCH shows 4,15 N 10:56 SEARCH). [text, [square, facing, map]]; [] none.
var _place_left := []
var _status_held := []          # the status cells as the refresh drew them, while _place_line runs (main chat 262)
var _place_left_text := ""       # the line taken as the step leaves the map (_after_vm's NEW_ECL)


func _on_typed(text: String) -> void:
	_typed.visible = false
	_typed.release_focus()
	if _vm.state == EclVM.State.INPUT:
		if dev_typed_hook.is_valid():
			dev_typed_hook.call(text)
		_vm.answer_input(text)
		_after_vm()
		if _vm.state == EclVM.State.INPUT:
			# Chat 122: an answer the original asks for again (a number with a letter, over 65536, empty): the field
			# again, empty; editing restarts once the LineEdit has ended it after its own submit.
			_typed.call_deferred("edit")
		_show()


func _on_goto_closed() -> void:
	_goto.visible = false


func _on_goto_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel"):
		_goto.release_focus()


func _on_goto(text: String) -> void:
	_goto.visible = false
	if text.strip_edges().to_lower() == "ending":
		# For testing: the end-of-game screens without playing to the end.
		_vm.program = 8
		_run_program()
		return
	var parts := text.strip_edges().split(" ", false)
	if parts.size() >= 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
		_pos = Vector2i(clampi(parts[0].to_int(), 0, 15), clampi(parts[1].to_int(), 0, 15))
		if parts.size() >= 3:
			var d := "NESW".find(parts[2].substr(0, 1).to_upper())
			if d >= 0:
				_facing = d as DungeonView.Dir
	_show()


## Writes the area's event script, disassembled, to <project>/captures/.
func _dump_script() -> void:
	var e: Dictionary = _maps[_map_index]
	var file_no := int(String(e.file).trim_prefix("GEO").trim_suffix(".DAX"))
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % file_no))
	if ecl == null or not ecl.blocks.has(e.id):
		_status.text = "No event script with this map's id in ECL%d.DAX" % file_no
		return
	var dir := ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join("ECL%d_%d.txt" % [file_no, e.id])
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(_script(file_no, e.id, ecl).disassemble() + "\n")
	_status.text = "Wrote %s" % path.get_file()


## Saves the current view (4x, PNG) and its slot report to <project>/captures/.
func _capture() -> void:
	if _walls == null:
		return
	var e: Dictionary = _maps[_map_index]
	var dir := ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var base := dir.path_join("%s_%d-%d-%s_%s" % [
		String(e.file).get_basename(), _pos.x, _pos.y, DungeonView.DIR_NAMES[_facing], stamp])
	var img := DungeonView.to_image(_dungeon.render(e.map, _walls, _pos.x, _pos.y, _facing))
	img.resize(DungeonView.SIZE * 4, DungeonView.SIZE * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(base + ".png")
	var f := FileAccess.open(base + ".txt", FileAccess.WRITE)
	if f:
		f.store_string("%s block %d (%s)\n" % [e.file, e.id, _area_name(e)])
		f.store_string(_dungeon.report(e.map, _walls, _pos.x, _pos.y, _facing) + "\n")
	_status.text = "Captured %s.png / .txt" % base.get_file()


## Quick save (F2) / quick load (F3): the whole game state in one file, so a test can
## start exactly where it's needed. Saved in the project's saves/ folder when run from the
## editor (git-ignored), otherwise in Godot's user folder.
func _save_path() -> String:
	# Testing aid for the lab: --save=<path> uses that quick save file instead.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--save="):
			return arg.trim_prefix("--save=")
	if OS.has_feature("editor"):
		var dir := ProjectSettings.globalize_path("res://saves")
		DirAccess.make_dir_recursive_absolute(dir)
		return dir.path_join("quicksave.cfg")
	return "user://quicksave.cfg"


## The anti-magic shell (ECL 0x49E5 above 0) outside fights: no CAST in walking and camp CAST (GAME.OVR
## 0x17BB2), no USE in any item list (0x21FD6 tests it for the walking, camp and shop lists too).
## Set as each screen opens; the fight sets and clears the sheet's flag itself.
func _sync_shell() -> void:
	var on: bool = _vm.read_byte(0x49E5) > 0
	_camp.anti_magic = on
	CharacterSheet.anti_magic = on


func _quick_save() -> void:
	# Main chat 231: on Curse's overland block a script menu is always up (the edge's, a town's); the original saves
	# there through CAMP and its load runs the block's init back to that menu. Ours refused there.
	if _busy or (_vm.state == EclVM.State.MENU and not _curse_overland_block()) or _vm.ecl == null:
		_status.text = "Can't save in the middle of an event; finish it first."
		_note_24("CAN'T SAVE NOW.")
		return
	var cfg := ConfigFile.new()
	cfg.set_value("place", "map_file", String(_maps[_map_index].file))
	cfg.set_value("place", "map_id", int(_maps[_map_index].id))
	cfg.set_value("place", "x", _pos.x)
	cfg.set_value("place", "y", _pos.y)
	cfg.set_value("place", "facing", int(_facing))
	cfg.set_value("script", "file", _vm_file)
	cfg.set_value("script", "block", _vm_block)
	# SAVE puts the game speed into the script cell (SPEED_CELL, GAME.OVR 0x1FECE), as
	# _save_original does: the original's saves hold it there (chat 78, check 172).
	_vm.mem[SPEED_CELL] = CampScreen.speed
	_vm.hi.erase(SPEED_CELL)
	_pics_to_mem()
	var mem_now := _vm.mem
	var hi_now := _vm.hi
	if _curse_overland_block() and _vm.state == EclVM.State.MENU and _pass_mem.size() == 3 and _pass_mem[2] == _vm.moves:
		_vm.mem = (_pass_mem[0] as PackedByteArray).duplicate()
		_vm.hi = (_pass_mem[1] as Dictionary).duplicate()
		_vm.mem[SPEED_CELL] = CampScreen.speed
		_vm.hi.erase(SPEED_CELL)
		_pics_to_mem()
	cfg.set_value("script", "memory", _vm.mem)
	cfg.set_value("qol", "speed", CampScreen.speed)
	cfg.set_value("qol", "pics", _vm.mem[PICS_CELL])
	cfg.set_value("script", "memory_hi", _vm.hi)
	_vm.mem = mem_now
	_vm.hi = hi_now
	cfg.set_value("script", "overland", [_vm.on_overland, _vm.overland_band])
	# Main chat 253 (P193): the area's LOAD_AREA_MAP / LOAD_AREA_DECO as they stand, so a load draws the walls the
	# party saved with (ours kept whatever the game before the load had loaded: Curse drew another area's walls).
	cfg.set_value("script", "area", [_vm.area_map.duplicate(), _vm.area_deco.duplicate(), _load_deco])
	cfg.set_value("qol", "visited", _automap.to_save())
	cfg.set_value("qol", "offers", PackedStringArray(_vm.shown_texts.keys()))
	cfg.set_value("qol", "messages", _msg_log.to_save())      # P58
	cfg.set_value("qol", "rememorize", Rememorize.to_save(_party))   # combat lane (C11-2)
	cfg.set_value("qol", "conveniences", Conveniences.to_save())     # main chat 201
	var before := ConfigFile.new()       # the quick save's name stays too (Q22 (c), the combat lane)
	if before.load(_save_path()) == OK and String(before.get_value("qol", "label", "")) != "":
		cfg.set_value("qol", "label", before.get_value("qol", "label"))
	var members := []
	for m in _party:
		var items := []
		for it in m.items:
			items.append(it.to_record())
		members.append({"name": m.name, "record": m.to_record(), "money": m.money, "items": items, "hp": m.hp,
			"experience": m.experience, "status": m.status, "memorized": m.memorized,
			"spell_book": m.spell_book, "affects": m.affects, "npc": m.npc, "quick_order": m.quick_order})
		if m.has_meta(LevelDrain.DRAINED_META) and not (m.get_meta(LevelDrain.DRAINED_META) as Array).is_empty():
			members[-1]["drained"] = m.get_meta(LevelDrain.DRAINED_META)     # bug #8's fix (Combat Chat 36)
		if m.has_meta(PartyMember.GAME_RECORD_META):
			members[-1]["game_record"] = m.get_meta(PartyMember.GAME_RECORD_META)   # Curse's own record (main chat 182)
	cfg.set_value("party", "members", members)
	var roster := []
	for m in _party_menu.roster:
		var items := []
		for it in m.items:
			items.append(it.to_record())
		roster.append({"record": m.to_record(), "items": items, "affects": m.affects})
	cfg.set_value("party", "roster", roster)
	var err := cfg.save(_save_path())
	_status.text = "Saved." if err == OK else "Save failed (error %d)." % err
	_note_24("GAME SAVED." if err == OK else "THE GAME COULDN'T BE SAVED.")


## P39 (QoL, an exception to the pause, Jeremy 2026-11-14): F2 / F3 say what happened on
## row 24 of the walking screen, in place of its menu, for a moment.
var _row24_note := ""
var _row24_colour: int = GameScreen.WHITE
var _row24_until := 0


func _note_24(text: String, colour: int = GameScreen.WHITE, ms: int = 1500) -> void:
	_row24_note = text
	_row24_colour = colour
	_row24_until = Time.get_ticks_msec() + ms
	_show()
	await SafeWait.secs(self, ms / 1000.0 + 0.1)
	if Time.get_ticks_msec() >= _row24_until and _row24_note == text:
		_row24_note = ""
		_show()


## START.EXE 0x709:0xD68's note: row 24 cleared, the text in yellow, a script DELAY (game speed x 225 ms, 0x709:0xDBE,
## a plain wait), row 24 cleared; `then` runs after it. The game reads no keys meanwhile: chat 125 (DOSBox, check 33's
## start at speed 4, 18,20 E: Right into the river, then Left and Up typed during the note) took only the last key
## (18,19 N; Left Left: one step); in plain walking the same three keys all step. Ours walked on during the note
## (17,19 N). Keys typed during it are now type-ahead (`_busy`: the last one is taken after).
func _note_24_wait(text: String, then: Callable = Callable()) -> void:
	var ms := TEXT_SPEED * 225
	_busy = true
	_note_24(text, GameScreen.YELLOW, ms)
	await SafeWait.secs(self, ms / 1000.0)
	if _row24_note == text:
		_row24_note = ""
	_busy = false
	if then.is_valid():
		then.call()
	_show()
	_type_ahead_go()


## Lab aid: the first item in the game's treasure and monster lists whose full name starts
## with `name` (identified).
func _find_listed_item(name: String) -> GameItem:
	var words := ItemNames.shared(_game_path)
	for file in ["ITEM1", "ITEM2", "ITEM3", "ITEM4", "ITEM5", "ITEM6", "ITEM7", "ITEM8",
			"MON2ITM", "MON3ITM", "MON5ITM", "MON6ITM", "MON7ITM", "MON8ITM"]:
		var dax := DaxFile.open(_game_path.path_join(file + ".DAX"))
		if dax == null:
			continue
		for id in dax.ids():
			var b: PackedByteArray = dax.blocks[id]
			for o in range(0, b.size() - 62, 63):
				var it := GameItem.from_record(b.slice(o, o + 63))
				it.raw[53] = 0
				var n := words.name_of(it)
				if n.to_upper().begins_with(name.to_upper()):
					it.name = n
					return it
	return null


func _battle_check(spec: String) -> void:
	var a := spec.split(":")
	var image_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--battle-image="):
			image_path = arg.trim_prefix("--battle-image=")
	for i in _maps.size():
		if _maps[i].file == a[0] and _maps[i].id == int(a[1]):
			var facing := "NESW".find(a[4])
			if "--battle-strong" in OS.get_cmdline_user_args():
				# Lab aid, as mksave.py's "strong": 200 HP, AC -10, THAC0 1.
				for m in _party:
					m.raw[0x2D] = 59        # THAC0 1 (60-based)
					m.raw[0xA9] = 70        # AC -10
					m.raw[0x32] = 200
					m.raw[0x11B] = 200
					m.base_thac0_60 = 59
					m.base_ac_60 = 70
					m.hp_max = 200
					m.hp = 200
					m.recalculate(_types)
			for arg in OS.get_cmdline_user_args():
				if arg.begins_with("--battle-give="):     # --battle-give=<member>:<item name start>
					var g := arg.trim_prefix("--battle-give=").split(":")
					var it := _find_listed_item(g[1])
					if it != null and int(g[0]) < _party.size():
						it.readied = true
						_party[int(g[0])].items.append(it)
						print("gave %s to %s" % [it.name, _party[int(g[0])].name])
			var rows := [[int(a[6]), int(a[7]), int(a[8])]]
			for k in range(10, a.size()):     # more monster rows: id,count,picture
				var r := a[k].split(",")
				rows.append([int(r[0]), int(r[1]), int(r[2])])
			_combat.run_check(_game_path, _maps[i].map, int(a[2]), int(a[3]), facing, _party,
				int(a[5]), rows, int(a[9]), image_path)
			for arg in OS.get_cmdline_user_args():
				if arg.begins_with("--battle-morale="):
					_combat.set_morale_base(int(arg.trim_prefix("--battle-morale=")))
			for arg in OS.get_cmdline_user_args():
				if arg.begins_with("--battle-fight="):
					var f := arg.trim_prefix("--battle-fight=").split(":")
					_combat.run_fight(int(f[0]), f[1] if f.size() > 1 else "")
	get_tree().quit()


## Saves the game in the original's own format as SAVGAM<letter>.DAT with its CHRDAT files in
## the game folder (OriginalSave), as the original's SAVE does: it loads in the original too.
## The game speed (ALTER's SPEED, DS:0x49E2) is part of a save: SAVE copies it into this cell
## (GAME.OVR 0x1FECE, the first array's +0x1F8) and LOAD puts it back (0x1F8F6); a new game starts
## at 1 (0xE999). Ours started every game at 4 and never saved it (Combat Chat 22).
const SPEED_CELL := 0x49FC
## ALTER PICS (chat 102, DOSBox, check 376): the original keeps it in this cell and its saves: 2 monsters
## on, 1 portraits on (3 both, a new game's; 0 both off).
const PICS_CELL := 0x49FF


func _pics_to_mem() -> void:
	_vm.mem[PICS_CELL] = (2 if CampScreen.show_monsters else 0) | (1 if CampScreen.show_portraits else 0)
	_vm.hi.erase(PICS_CELL)


func _pics_from(v: int) -> void:
	CampScreen.show_monsters = v & 2 != 0
	CampScreen.show_portraits = v & 1 != 0


## Camp's SAVE. Silver Blades counts its camp saves in a word (content/<game>/game.json "camp_save_counter", the cell:
## the engine's 0x4A3C), one more before each save (Talonius' Silver Blades camp.pas, read only). The rebuild then asks
## the rule book's question at 30 and starts again from 0; the GOG copy doesn't (DOSBox, main chat 253: the Player's
## save E holds 394, saved again in camp as 395, no question asked), so ours only counts.
func _camp_save(letter: String) -> bool:
	var at := String(GameData.game().get("camp_save_counter", ""))
	if at != "":
		_vm.write_var(at.hex_to_int(), _vm.read_var(at.hex_to_int()) + 1)
	return _save_original(letter)


func _save_original(letter: String) -> bool:
	if _vm.ecl == null and _starting_party:
		# Before the adventure starts (lab, 2026-11-13): the original saves data set 3, an
		# empty script image and the party (its square bytes 15, 1, facing 6); loading that
		# save goes back to this party menu.
		var blank := PackedByteArray()
		blank.resize(_vm.mem.size())
		# The engine bytes the original has set at that point; without them it won't load
		# the save (lab: these three and the 0 at 0x3207 are enough).
		blank[SPEED_CELL] = CampScreen.speed
		blank[0x49FF] = 3
		blank[EclVM.FILE_SET] = 3
		var ok0 := OriginalSave.write(_game_path, letter, 3, blank, 15, 1, 3, _party, false)
		_party_menu.save_failed = not ok0
		print("   (saved game %s before the adventure%s)" % [letter.to_upper(), "" if ok0 else ": FAILED"])
		return ok0
	if _vm.ecl == null:
		_status.text = "Can't save here."
		_party_menu.save_failed = true
		return false
	var kov_map := _kov_map_up()
	if not _vm.on_overland and not kov_map:
		_sync_position_to_vm(_facing, true)
	# The engine values the original writes into the image only at save time (GAME.OVR
	# 0x1FE77-0x1FEFE) and reads back on load: the data set at 0x6E12 (its GEO and WALLDEF
	# files) and the three wall-set slots at 0x4AFA-0x4AFC with their numbers 1-3 at
	# 0x4AFD-0x4AFF. Lab (chat 22): a save ours made in Sokal Keep after the Slums kept the
	# Slums' 2 and 2, 4, 1 there, and the original stopped with "Unable to load geo in
	# Load3DMap" (then "...wallset in LoadWallSet"); with 4 and 1, 5, 9 it loads and plays.
	# GAME.OVR 0x1FECE writes the speed into the live script memory, not just the file's copy.
	_vm.mem[SPEED_CELL] = CampScreen.speed
	var count_at := String(GameData.game().get("save", {}).get("count_cell", "")).hex_to_int()
	if count_at > 0:
		# Champions (main chat 269, DOSBox: the Player's p351 save G, 7, loaded and saved to H 8, then I 9 in the same
		# camp): each save adds 1 to the cell before writing it.
		# Main 319 (klab tr319, S6's save: 9 → the copy-protection word asked → 0 in the file; 7, 8, 9 before with no
		# word): at count_wraps_at the original asks its word and writes 0 (Silver Blades' camp save does the same at 30).
		var n: int = _vm.read_var(count_at) + 1
		var wrap := int(GameData.game().get("save", {}).get("count_wraps_at", 0))
		_vm.write_var(count_at, 0 if wrap > 0 and n >= wrap else n)
	_pics_to_mem()
	var mem := _vm.mem.duplicate()
	mem[EclVM.FILE_SET] = _vm_file
	# Ours keeps the door menu's flags in these cells; the original keeps them elsewhere (DS
	# 0x6DDE), so its saves have 0 here. _enter_script sets them again on a load.
	for a in [DOOR_TRY_BASH, DOOR_TRY_PICK, DOOR_TRY_KNOCK]:
		mem[a] = 0
	var hi := _vm.hi.duplicate()
	mem[SPEED_CELL] = CampScreen.speed
	hi.erase(SPEED_CELL)
	# In the wilderness the original keeps its slots as they stand (lab, chat 25: after a NEW_ECL into
	# 7:26 from the Slums its save still had the Slums' 2, 4, 1; after loading a game there, wall set
	# 0 in slot 1 and nothing in 2-3, 0 / 0xFFFF, the state a new game starts with): the cells hold
	# them (load_original_save puts the reset state there). In a dungeon, its own wall sets.
	var walls: Array = _vm.area_deco if _vm.area_deco.size() == 3 else _deco
	if walls.size() == 3 and int(walls[0]) == 127 and not _vm.on_overland:
		# LOAD_AREA_DECO 127 (the city's) loads wall set 0 into slot 1, which fills all three
		# (GAME.OVR 0x1A6B; WALLDEF3's block 0 is three slots long): the original's saves in New
		# Phlan (checks 1 and 5) hold the reset state.
		for i in 6:
			mem[0x4AFA + i] = WALL_SLOTS_RESET[i] & 0xFF
			hi[0x4AFA + i] = WALL_SLOTS_RESET[i] >> 8
	elif walls.size() == 3 and not _vm.on_overland:
		# Chat 27 (Player 2's request): a slot with no wall set of its own (255, or an id with no
		# WALLDEF block: the block before it fills it) is saved empty, id and number 0xFFFF; the
		# original stopped on "Unable to load wallset" for ours' 255 (8:13) and 25 (5:x). Lab: the
		# original's own save in 8:13 (LOAD_AREA_DECO 17, 18, 255) holds 17, 18, 0xFFFF / 1, 2, 0xFFFF.
		var wd_path := _game_path.path_join("WALLDEF%d.DAX" % _vm_file)
		# Curse has no WALLDEF1 (ECL1 is the overland's script: main chat 191).
		var wd := DaxFile.open(wd_path) if FileAccess.file_exists(GameData.real_path(wd_path)) else null
		for i in 3:
			var id := int(walls[i])
			if id == 255 or id == 127 or (wd != null and not wd.blocks.has(id)):
				mem[0x4AFA + i] = 0xFF
				mem[0x4AFD + i] = 0xFF
				hi[0x4AFA + i] = 0xFF
				hi[0x4AFD + i] = 0xFF
				continue
			mem[0x4AFA + i] = id & 255
			mem[0x4AFD + i] = i + 1
			hi.erase(0x4AFA + i)
			hi.erase(0x4AFD + i)
	# Saving over a named slot keeps its name (Jeremy, Q22 (c), 2026-11-17; the combat lane): read before
	# the save is written, while the slot's companion still belongs to it.
	var label := String(CompanionSave.summary(_game_path, letter).label)   # the list's parse, kept (P255)
	# The wall sets as worked out above, as six words (ids, then slot numbers). A game whose save keeps them in its tail
	# (Curse: content/<game>/game.json save.wall_sets) gets them there, and its cells as the scripts left them.
	var wall_words := []
	for i in 6:
		wall_words.append(mem[0x4AFA + i] | (int(hi.get(0x4AFA + i, 0)) << 8))
	if _overland_tail.size() == 6 and _vm.area_deco.is_empty():
		wall_words = _overland_tail.duplicate()     # an overland load's, as loaded (main chat 191)
	if GameData.save_offset("wall_sets", -1) >= 0:
		for i in 6:
			mem[0x4AFA + i] = _vm.mem[0x4AFA + i]
			if _vm.hi.has(0x4AFA + i):
				hi[0x4AFA + i] = _vm.hi[0x4AFA + i]
			else:
				hi.erase(0x4AFA + i)
	var ok := OriginalSave.write(_game_path, letter, _vm_file, mem, _vm.read_byte(EclVM.PARTY_X),
		_vm.read_byte(EclVM.PARTY_Y), _vm.read_byte(EclVM.PARTY_DIR), _party, true, hi,
		2 + _vm.overland_band if _vm.on_overland else 1, _vm.read_byte(EclVM.WALL_AHEAD),
		_vm.read_byte(EclVM.SQUARE_INFO), wall_words,
		[3, 2] if kov_map else ([_vm.prev_ifc, 2] if _off_3d() or bool(GameData.game().get("save", {}).get("prev_state_3d", false)) else []),
		_vm.wall_set)
	var qol := {"visited": _automap.to_save(), "offers": PackedStringArray(_vm.shown_texts.keys()),
		"rememorize": Rememorize.to_save(_party), "drained": _drained_to_save(), "messages": _msg_log.to_save(),
		"conveniences": Conveniences.to_save()}
	if label != "":
		qol["label"] = label
	if ok:
		_save_vault(letter)
	if ok and not CompanionSave.write(_game_path, letter, qol):
		print("   (saved game %s: the automap's companion file couldn't be written)" % letter.to_upper())
	_status.text = ("Saved game %s." if ok else "Couldn't write saved game %s.") % letter.to_upper()
	_party_menu.save_failed = not ok
	print("   (saved game %s%s)" % [letter.to_upper(), "" if ok else ": FAILED"])
	return ok


## The classes each member's level drains took, newest last (LevelDrain.DRAINED_META: bug #8's fix,
## Combat Chat 36), in the slot's companion ([qol] drained, by name) so a slot load keeps them as a
## quick save does (Combat Chat 36's note; main chat 76). The original's record has no room for them.
func _drained_to_save() -> Dictionary:
	var d := {}
	for m in _party:
		var taken: Array = m.get_meta(LevelDrain.DRAINED_META, [])
		if not taken.is_empty():
			d[m.name] = PackedInt32Array(taken)
	return d


func _drained_from_save(d: Variant) -> void:
	for m in _party:
		if m.has_meta(LevelDrain.DRAINED_META):
			m.remove_meta(LevelDrain.DRAINED_META)
		if d is Dictionary and (d as Dictionary).has(m.name):
			m.set_meta(LevelDrain.DRAINED_META, Array(d[m.name]))


## The original's wall-set slots as a new game starts them (GAME.OVR 0xE906-0xE963): wall set 0
## in slot 1, slots 2 and 3 empty (-1), in the cells 0x4AFA-0x4AFC (ids) and 0x4AFD-0x4AFF
## (numbers). A game loaded in the wilderness has them so too (lab, chat 25, 7:26).
const WALL_SLOTS_RESET := [0, 0xFFFF, 0xFFFF, 1, 0xFFFF, 0xFFFF]


func _wall_slots_reset() -> void:
	# A game whose save keeps the wall sets in its tail (Curse) has script cells here (Curse's 0x4CFA-0x4CFF: 0x4CFD the
	# game won, 0x4CFE ECL2 block 4's flags): nothing of Pool's goes into them (main chat 182).
	if GameData.save_offset("wall_sets", -1) >= 0:
		return
	for i in 6:
		_vm.write_var(0x4AFA + i, WALL_SLOTS_RESET[i])


## Loads one of the original's own saved games (SAVGAM<letter>.DAT with its CHRDAT<letter>n
## character files) as found in the game folder. The save holds: byte 0 the data set
## (ECLn/GEOn), then the ECL memory cells as words (0x4900-0x4CFF the game's flags and clock, 0x6B00-0x6EFF,
## 0x9700-0x98FF: OriginalSave.cell_address), the
## area's script with its tables as they stood (from 0x1401, the block identifies the area),
## the party's square at 0x3201 (x, y, facing x2), and from 0x3209 the character file names
## (a length byte and 40 bytes each).
func load_original_save(letter: String) -> bool:
	_vault_letter = letter.to_upper()
	_vault_dirty = false     # Death Knights: a load reads the slot's vault again (Pools' LoadVault, read only)
	var saves := GameData.save_folder(_game_path)     # the game's save folder (main chat 204, P165: GOG's Curse C:\SAVE\)
	var path := saves.path_join(GameData.save_file(letter))
	var s := GameData.read_bytes(path)
	# Silver Blades' save holds no script bank (game.json "save" script_bytes 0; main chat 253): everything after the
	# cells comes 0x1E00 bytes earlier, the square at OriginalSave.pos_at() (0x1401) and the interface bytes after it.
	var pos_at := OriginalSave.pos_at()
	var min_size := 0x3300 - (OriginalSave.SCRIPT_BYTES - OriginalSave.script_bytes())
	# Pools of Darkness' .PTY (game.json "save" layout byte_bank; main chat 304, docs/pools-changes.md 7.7): bank 0 as
	# bytes, then the square; one data set (ECL1), no set byte.
	var bank := OriginalSave.bank_save()
	if OriginalSave.cell_bytes() or bank:
		min_size = GameData.save_offset("size", min_size)     # Death Knights' .PTY, 2,913 bytes (Combat Chat 210)
	_menu_was_wild = false
	CurseTraining.victory_start = false   # and by a load
	_move_mode = false     # main chat 254: as the original's load (the game loop zeroes move mode)
	if s.size() >= min_size:
		_record_start("slot", letter)
	if s.size() < min_size:
		_status.text = "No saved game %s." % letter.to_upper()
		return false
	var set_no := 1 if bank else s[0]
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % set_no))
	if ecl == null:
		return false
	# The party (its file names from 0x3209 in Pool's save, 0x3215 in Curse's: content/<game>/game.json "save").
	var loaded: Array[PartyMember] = []
	var names_at := GameData.save_offset("party_names", 0x3209)
	for k in 8:
		var o := names_at + k * 41
		var n := s[o]
		if n <= 0 or n > 12:
			continue
		var stem := s.slice(o + 1, o + 1 + n).get_string_from_ascii()
		var m := PartyMember.load_files(saves.path_join(stem + "." + RecordMap.record_extension()), saves.path_join(stem + ".ITM"))
		if m != null:
			_load_spells_file(m, saves.path_join(stem))
			m.recalculate(_types)
			if bool(GameData.game().get("load_recalcs_record", false)) and not SilverRules.active():
				# Curse works each record out again as the game loads (saveload: RecalcStats; Talonius' Curse, read
				# only): the load and movement (+0x1A5), THAC0, AC. An honest save can hold a stale movement (main chat
				# 221, check 872: the Player's p96i1 kept GARRET's 9 from before the efreeti fight's coins; the
				# original's load alone made it 6). Pool's load keeps the save's (main chat 164).
				m.refresh_load_word()
				# ... and then its class stats (RecalcClassStats: base THAC0, attacks, slots, saves, thief skills, the
				# item mask), as the load's last step (Talonius' Curse saveload.pas, read only; the fight's start runs
				# RecalcStats only, combatst.pas). DOSBox, Combat Chat 125 pat/: MATHEW (MU 10 under old fighter 9)
				# saved with base THAC0 44 and 2 half-attacks fought with 48 and 3; ours parted at draw 382.
				# A level past the class tables (Curse's run to 12) makes the original read past their end; ours keeps the
				# save's bytes then (checks 790, 791: a made-to-order paladin 25 and ranger 25, whose saves the original
				# wrote with its own past-the-end slots 186/188/49 and base THAC0 43).
				var lct := ClassTables.shared(_game_path)
				var in_table := lct != null and not lct.thac0_60.is_empty()
				for c in (lct.thac0_60.size() if in_table else 0):
					var top := (lct.thac0_60[c] as Array).size() - 1 if lct != null else 0
					if m.level_in(c) > top or CurseTraining.old_level(m, c) > top:
						in_table = false
				if in_table:
					CurseTraining.recalc(m, lct, SpellTable.shared(_game_path), _game_path, _types)
			elif SilverRules.active():
				# Silver Blades' load ends with its class rules too (saveload.pas LoadChar; main chat 255, DOSBox: the
				# Player's save B loaded and saved again made ALWYN's third-level cleric slots 4 from the save's stale 3,
				# Wisdom 17).
				SilverRules.recalc(m, ClassTables.shared(_game_path), _types)
				# ... and its cache worked out again, as Curse's (game.json load_recalcs_record; main chat 293, DOSBox:
				# save D with NESSA's cached movement, load, THAC0 and AC poked to 3, 5, 30, 40 loaded with 12, 171, 41,
				# 54 in memory, her VIEW AC 6, THAC0 19, ENCUMBRANCE 171, MOVEMENT 12; ours had kept the save's).
				if bool(GameData.game().get("load_recalcs_record", false)):
					m.refresh_load_word()
			loaded.append(m)
	if loaded.is_empty():
		return false
	# Curse (main chat 184; Talonius' Curse LoadGame, read only): the loaded members' working files (<NAME>.GUY, .SWG,
	# .FX) are deleted.
	for m in loaded:
		OriginalSave.delete_char_files(_game_path, m)
	# A game saved before the adventure started (an empty script image, as the original writes
	# it from the starting party menu) goes back to that menu with its party.
	var started := false
	for b in s.slice(OriginalSave.SCRIPT_AT, OriginalSave.SCRIPT_AT + OriginalSave.script_bytes()):
		if b != 0:
			started = true
			break
	# Silver Blades (Talonius' Silver Blades eclvm.pas GameLoop, read only): the block is the cell 0x4BF2 (the engine's
	# 0x49F2), 0 before the adventure starts (the game then begins at ECL 17 on disk 2).
	var no_image := OriginalSave.script_bytes() == 0
	var saved_block := OriginalSave.cell_at(s, 0x49F2)
	if bank:
		# Pools (Talonius' Pools saveload.pas LoadGame and eclvm.pas GameLoop, read only): the block is the area script
		# bank 0's 0x16 names (areaScriptId, the save's byte 0x15), and 0 is the start script 16; the game loop runs it
		# whatever the save, so there is no party-menu save to go back to.
		saved_block = s[0x15] if s[0x15] != 0 else 16
		started = true
	elif no_image:
		started = saved_block != 0
	# Our additions from the companion file (CompanionSave): none, or a stale one, gives an
	# empty map.
	var extra := CompanionSave.read(_game_path, letter)
	_automap.from_save(extra.get("visited", {}))
	_shown_from_save(extra.get("offers", []))
	_msg_log.from_save(extra.get("messages", []))
	Conveniences.from_save(extra.get("conveniences", {}))     # main chat 201: none in the companion, all off
	if not started:
		_party.assign(loaded)
		_vm.party = _party
		_moons_from(s)
		_open_starting_party_menu()
		_status.text = "Loaded saved game %s." % letter.to_upper()
		return true
	# The area is the block whose script the saved image matches best (SaveSlots.area_block).
	var block_id := saved_block if no_image else SaveSlots.area_block(_game_path, s)
	if not ecl.blocks.has(block_id):
		block_id = -1
	if block_id < 0:
		_status.text = "Saved game %s: its area wasn't found." % letter.to_upper()
		return false
	_party.assign(loaded)
	_vm.party = _party
	Rememorize.from_save(_party, extra.get("rememorize", {}))   # combat lane (C11-2)
	_drained_from_save(extra.get("drained", {}))
	_timer.stop()
	_busy = false
	_type_ahead = null
	_vm.pic_loaded = -1
	_walk_path.clear()
	_held_message = ""
	_event_image = null
	_message.text = ""
	_mode = Mode.WALK
	# The three cell arrays, a word each (OriginalSave.cell_address), straight into memory (the
	# character window's cells too, not through its fields).
	_vm.hi.clear()
	if bank:
		# Pools: bank 0 into the byte bank and each routed cell into its engine home (the clock, the speed, the map id
		# 0x13, the area script 0x16 ...: content/pools/ecl.json "banks"); the square from the save's 0x400.
		OriginalSave.bank_from_pty(s, _vm)
	for k in (0 if bank else OriginalSave.CELLS):
		var a := OriginalSave.cell_address(k)
		var c := OriginalSave.cell_of(s, k)      # a word, or Death Knights' byte (Combat Chat 210)
		_vm.mem[a] = c[0]
		if c[1] != 0:
			_vm.hi[a] = c[1]
	# GAME.OVR 0x1F8F6: the load zeroes the party-size cell (ours counts the party).
	_vm.mem[EclVM.PARTY_SIZE] = 0
	CampScreen.speed = clampi(_vm.mem[SPEED_CELL], 0, 9)
	_pics_from(_vm.mem[PICS_CELL])
	# SEARCH carries over in the save (0x6DCA is one of its cells): DOSBox, main chat 111, check 441's end saved
	# while searching loads with SEARCH on the place line and 10-minute steps; ours had dropped it.
	_searching = _vm.mem[SEARCH_FLAG] != 0
	# The map the save names (GAME.OVR 0x1FBB3, in LOAD before the init): in a 3D area (view
	# byte 0x49FA below 2) the original loads GEO<data set> block [0x49C5], the map last loaded,
	# then the wall sets of 0x4AFA-0x4AFF. Inits that see 0x49F2 already naming their block skip
	# their LOAD_AREA_MAP (5:4 0x9B6D, 5:7 0x9A42), so without this the party stood on whatever
	# map was up before (chat 29, Player 3: New Phlan's).
	# Curse keeps its interface state at 0x3206 (its 3D view is the flag 0x4BE6, the engine's 0x49E6; Talonius' Curse
	# saveload.pas, read only): content/curse/game.json "save" view_from_flag (main chat 181).
	var view_3d: bool = s[pos_at + 5] < 2
	if bool(GameData.game().get("save", {}).get("view_from_flag", false)):
		view_3d = _vm.mem[EclVM.VIEW_3D] != 0
	if view_3d:
		var geo := "GEO%d.DAX" % set_no
		for i in _maps.size():
			if _maps[i].file == geo and _maps[i].id == _vm.read_byte(EclVM.AREA_MAP_ID):
				_maps[i].map = GeoMap.decode(_maps[i].block)
				_map_index = i
				_vm_map = i
				_walls_for = -1
				_vm.mark_loaded_map(_maps[i].id)   # Pools: the load reads the map again (EclVM.mark_loaded_map)
				break
	# The saved wall ahead (0x3204), as the original reads it back before the init (chat 61).
	_vm.write_byte(EclVM.WALL_AHEAD, s[pos_at + 3])
	# Main chat 191 (check 704; Talonius' Curse saveload LoadGame, read only): on the overland map nothing loads a map or
	# wall sets, so the original saves again the square's byte (0x3205) and the wall sets (the tail's six words) it
	# loaded: DOSBox, the Player's p113v3_voonlar_full loaded, ENTER CITY, LEAVE, CAMP SAVE: 0x93 and 3/1, 8/2, none,
	# the last 3D area's. Kept until a script loads wall sets again.
	_overland_tail = []
	_load_chain = false
	# The interface state (EclVM.ifc_state): LoadGame keeps the saved one as the state before (0x3207), the game loop
	# sets the overland's or the 3D view's by the cell (Talonius' Curse saveload, eclvm GameLoop, read only).
	_vm.prev_ifc = s[pos_at + 6]
	if GameData.save_offset("wall_set_at", -1) >= 0:
		_vm.wall_set = s[GameData.save_offset("wall_set_at", -1)]     # Death Knights' loaded wall set (Combat Chat 210)
		if _vm.wall_set == 0:
			# None loaded (a save made at the party menu, the Coach's B): the new game's (BEGIN ADVENTURING loads it).
			_vm.wall_set = int(GameData.game().get("new_game", {}).get("wall_set", 0))
	_vm.ifc_state = 4 if view_3d else 3
	var walls_at := GameData.save_offset("wall_sets", -1)
	_no_map = false
	# Main chat 199 (check 741, DOSBox: the Player's p106a1 in the Cave of the Beholder, ECL4.34 on GEO4's map 33): the
	# original draws a load with the wall sets it loaded before the save (its tail: 3, 8, none); an init that returns
	# before its LOAD_AREA_DECO (4.34's when 0x49F2 is already 34) loads none, and ours took map 33's own script's (the
	# Shrine's). The running script's own LOAD_AREA_DECO for its map is what its init loaded (the tail can't say it:
	# check 744, the glen's 17, 18, 16 saves as 17, none, 16, set 17's block filling slot 2).
	_load_deco = view_3d and walls_at >= 0
	if _load_deco:
		_vm.area_deco = []       # what the init loads now, else the running script's own (below, the walls' build)
	if not view_3d and _overland_flag_game() and walls_at >= 0:
		_no_map = true
		_vm.area_deco = []
		for i in 6:
			_overland_tail.append(s.decode_u16(walls_at + 4 * (i % 3) + (2 if i >= 3 else 0)))
	# The saved square, so the init sees it (_enter_script writes _pos and _facing to the VM).
	_pos = Vector2i(s[pos_at] & 15, s[pos_at + 1] & 15)
	_facing = ((s[pos_at + 2] / 2) & 3) as DungeonView.Dir
	# The area's init runs from the saved image with the saved flags, and what it writes stays
	# (the original: LOAD sets 0x49F8, the main loop skips the block load, runs the area entry
	# 0x7689 and the init, and puts nothing back; lab, chat 24: 7:26's init zeroes 0x4A1E and
	# the original's save after a load and two steps has 0). Only the square goes back.
	# Silver Blades loads the block afresh from its ECL (LoadEclScript, then EclInit keeping 0x4C00-0x4C1F and
	# 0x7F79-0x7F82 for a loaded save: Talonius' Silver Blades eclmenu.pas, read only).
	var code_len := 0 if no_image else EclScript.decode(ecl.blocks[block_id]).code.size()
	_enter_script(set_no, block_id, true, false, true,
			PackedByteArray() if no_image else s.slice(OriginalSave.SCRIPT_AT, OriginalSave.SCRIPT_AT + code_len))
	# The rest of the image (0x1E00 bytes in all) as saved: what longer scripts left past this one's
	# end, which the original loads back and saves again (lab, chat 25: 7:26's save, 856 bytes).
	for i in range(code_len, OriginalSave.script_bytes()):
		_vm.mem[EclScript.BASE + i] = s[OriginalSave.SCRIPT_AT + i]
	# The view is the save's (0x3206), whatever the init's LOAD_AREA_MAP loads: the original sets the
	# wilderness view (DS:0x49FA 2-4) only in the arrival routine, from the block number (GAME.OVR 0x3F4C:
	# 25, 26, 27), which a load doesn't run (the main loop 0x403E). Chat 70, Player 33's p20a3_s11k: saved
	# camped in 7:17's camp with the NEW_ECL to 26 still pending (image 26, 0x49F2 17, view 1): the original
	# loads it in the 3D view on 7:17's map, 26's script running (its LARGE NOMAD CAMP one step on); ours put
	# the party in the wilderness.
	if view_3d and _vm.on_overland:
		_vm.on_overland = false
	if _vm.on_overland:
		_wall_slots_reset()
	_pos = Vector2i(s[pos_at] & 15, s[pos_at + 1] & 15)
	_facing = ((s[pos_at + 2] / 2) & 3) as DungeonView.Dir
	# Combat Chat 146 (Curse): the loaded init's own place writes stay (Talonius' Curse eclvm GameLoop, read only:
	# EclInit, CallEclScript(vmRun[5]), nothing put back). DOSBox wk3 (main 243's made start wk33, [4CE3] 0): 4.34's
	# init sets 12,7 W and walks the corridor seven steps to 5,7; ours put the saved 5,7 back and walked to 14,7.
	if bool(GameData.game().get("save", {}).get("load_init_waits", false)):
		var vx := _vm.read_byte(EclVM.PARTY_X)
		var vy := _vm.read_byte(EclVM.PARTY_Y)
		if vx < GeoMap.SIZE and vy < GeoMap.SIZE:
			_pos = Vector2i(vx, vy)
			_facing = (_vm.read_byte(EclVM.PARTY_DIR) & 3) as DungeonView.Dir
	_sync_position_to_vm(_facing)
	if not _overland_tail.is_empty() or (_kov_map_up() and OriginalSave.cell_bytes()):
		# ... and Death Knights' map of the lands (Combat 223, DOSBox: slot H loaded, DS:0xC077 150 as saved, the last 3D
		# square's; ours wrote the map's byte for it).
		_vm.write_byte(EclVM.SQUARE_INFO, s[pos_at + 4])     # as loaded (main chat 191, above)
	# Main chat 191 (Curse's overland; Talonius' Curse eclvm GameLoop, read only): a game saved on the overland map
	# (0x4BE6 = 0) runs its saved script's init, and ECL1's init is the whole overland: it falls into the edge's loop and
	# waits at its menu (DOSBox: "YOU ARE AT THE EDGE OF VOONLAR ..." with ENTER CITY JOURNEY ON CAMP SEARCH AREA). That
	# wait stays; elsewhere the load ends the init as before.
	# Main chat 226: Curse's GameLoop runs the loaded init through wherever the save was made (CallEclScript(vmRun[5])
	# after EclInit; Talonius' Curse eclvm, read only), so a save from 4.35's cell loads straight into the trial's
	# NOT GUILTY / GUILTY (DOSBox, check 902's original end save, slot F; ours showed the text under the walk menu).
	# content/curse/game.json "save" load_init_waits.
	var init_waits := _overland_flag_game() and (_vm.mem[EclVM.VIEW_3D] == 0 \
			or bool(GameData.game().get("save", {}).get("load_init_waits", false)))
	if not (init_waits and not _vm.state in [EclVM.State.DONE, EclVM.State.IDLE, EclVM.State.NEW_ECL]):
		_vm.state = EclVM.State.DONE
	else:
		_load_chain = true       # the original's "loaded a saved game" until that init returns (_enter_script)
	_vm.typewriter = true    # chat 118: the original loads through its start (GAME.OVR 0xE974 sets DS:0x4A00)
	_rider_n = 1             # chat 120: the wilderness's rider as after an original load
	_rider_at = []
	_rider_away = false
	_status.text = "Loaded saved game %s." % letter.to_upper()
	if bool(GameData.game().get("save", {}).get("load_blanks_place", false)) and _vm.state == EclVM.State.DONE:
		# Pools (main chat 306, *seen*: pdlab from p231_inn3, data/c306/pd306/shot_p231_inn3/boot.png and keys1: no
		# place line after the load, nor after Enter, Esc and Right on the walking menu, until a step): blank until the
		# party moves or turns, as a script's blank line (EclVM.place_blank).
		_vm.place_blank = [_pos.x, _pos.y, int(_facing)]
	_show()
	return true


## A game whose 3D view is the script cell 0x4BE6 (Curse: 0 the overland map; content/<game>/game.json "save"
## view_from_flag); Pool's view is the save's interface byte and its wilderness bands.
func _overland_flag_game() -> bool:
	return bool(GameData.game().get("save", {}).get("view_from_flag", false))


## The offer texts a save says were shown (CompanionSave / the quick save's [qol] offers); none for
## an original's save without a companion (the tracker then knows those offers by their first step).
func _shown_from_save(keys) -> void:
	_vm.shown_texts.clear()
	if keys is Array or keys is PackedStringArray:
		for k in keys:
			_vm.shown_texts[String(k)] = true


func _quick_load() -> void:
	_record_start("quick")
	CurseTraining.victory_start = false
	_overland_tail = []
	_load_chain = false
	_no_map = false
	var cfg := ConfigFile.new()
	if cfg.load(_save_path()) != OK:
		_status.text = "No quick save yet (F2 in walk mode saves)."
		_note_24("NO QUICK SAVE YET.")
		return
	var map_file: String = cfg.get_value("place", "map_file", "")
	var map_id: int = cfg.get_value("place", "map_id", -1)
	var index := -1
	for i in _maps.size():
		if _maps[i].file == map_file and _maps[i].id == map_id:
			index = i
	if index < 0:
		_status.text = "Quick save names a map that isn't here."
		_note_24("THE QUICK SAVE DOESN'T FIT THIS GAME.")
		return
	# Stop anything in progress.
	_timer.stop()
	_busy = false
	_type_ahead = null
	_walk_path.clear()
	_held_message = ""
	_pending_move = -1
	_event_image = null
	_message.text = ""
	if _shop.visible:
		_shop.visible = false
	# Place and script.
	_mode = Mode.WALK
	_map_index = index
	_walls_for = -1
	_pos = Vector2i(cfg.get_value("place", "x", 8), cfg.get_value("place", "y", 8))
	_automap.from_save(cfg.get_value("qol", "visited", {}))
	_shown_from_save(cfg.get_value("qol", "offers", []))
	_msg_log.from_save(cfg.get_value("qol", "messages", []))
	Conveniences.from_save(cfg.get_value("qol", "conveniences", {}))     # main chat 201
	_facing = int(cfg.get_value("place", "facing", 0)) as DungeonView.Dir
	_vm_file = cfg.get_value("script", "file", 0)
	_vm_block = cfg.get_value("script", "block", -1)
	_move_mode = false     # main chat 254: a load starts on the walking menu (Silver Blades' game loop)
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % _vm_file))
	if ecl != null and ecl.blocks.has(_vm_block):
		_vm.load_script(ecl.blocks[_vm_block], "%d:%d" % [_vm_file, _vm_block])
	var memory: PackedByteArray = cfg.get_value("script", "memory", PackedByteArray())
	if memory.size() == _vm.mem.size():
		_vm.mem = memory
		_vm.hi = cfg.get_value("script", "memory_hi", {})
	if cfg.has_section_key("qol", "speed"):
		CampScreen.speed = clampi(int(cfg.get_value("qol", "speed")), 0, 9)
	# Chat 102: the save's PICS (ours' saves before it carry the cell as loaded from the original's).
	_pics_from(int(cfg.get_value("qol", "pics", _vm.mem[PICS_CELL])))
	var wild: Array = cfg.get_value("script", "overland", [false, 0])
	_vm.on_overland = wild[0]
	_vm.overland_band = wild[1]
	# Main chat 253 (P193): the area's map and wall sets as saved; a quick save from before has none, and draws with the
	# running script's own (as an original load does, _load_deco), never with what was loaded before this load.
	var area: Array = cfg.get_value("script", "area", [])
	if area.size() == 3:
		_vm.area_map = (area[0] as Array).duplicate()
		_vm.area_deco = (area[1] as Array).duplicate()
		_load_deco = bool(area[2])
	else:
		_vm.area_map = []
		_vm.area_deco = []
		_load_deco = not _vm.on_overland
	_area_map_seen = _vm.area_map.duplicate()
	_menu_was_wild = false
	_vm.state = EclVM.State.DONE
	_vm.clear_output()
	_vm.sprite_id = -1
	_vm_map = _map_index
	_sync_position_to_vm(_facing)
	# Party: whole records where the save has them (levels, trained values, party changes),
	# then money and items as saved.
	var members: Array = cfg.get_value("party", "members", [])
	if not members.is_empty() and (members[0] as Dictionary).has("record"):
		var rebuilt: Array[PartyMember] = []
		for saved in members:
			var m := PartyMember.from_bytes(saved.record, PackedByteArray())
			if (saved as Dictionary).has("game_record"):
				m.set_meta(PartyMember.GAME_RECORD_META, saved.game_record)
			m.raise_highest()     # the original's recount as the party is loaded (0x1F55A)
			rebuilt.append(m)
		_party.assign(rebuilt)
	_party_menu.roster.clear()
	for saved in cfg.get_value("party", "roster", []):
		var r := PartyMember.from_bytes(saved.record, PackedByteArray())
		r.items = _items_from(saved.get("items", []))
		r.affects = saved.get("affects", [])
		SpecialAffects.add(r, SpecialAffects.racial(r.race_id))
		r.recalculate(_types)
		_party_menu.roster.append(r)
	for i in mini(members.size(), _party.size()):
		var saved: Dictionary = members[i]
		_party[i].money = saved.get("money", _party[i].money)
		_party[i].hp = saved.get("hp", _party[i].hp)
		_party[i].experience = saved.get("experience", _party[i].experience)
		_party[i].status = saved.get("status", _party[i].status)
		_party[i].npc = saved.get("npc", 0)
		_party[i].quick_order = int(saved.get("quick_order", 0))
		if saved.has("drained"):
			_party[i].set_meta(LevelDrain.DRAINED_META, Array(saved.drained))
		elif _party[i].has_meta(LevelDrain.DRAINED_META):
			_party[i].remove_meta(LevelDrain.DRAINED_META)
		if saved.has("memorized"):
			var mem: Array[int] = []
			for v in saved.memorized:
				mem.append(int(v))
			_party[i].memorized = mem
			_party[i].spell_book = saved.get("spell_book", _party[i].spell_book)
			_party[i].affects = saved.get("affects", [])
			SpecialAffects.add(_party[i], SpecialAffects.racial(_party[i].race_id))
		_party[i].items = _items_from(saved.get("items", []))
		_party[i].recalculate(_types)
	Rememorize.from_save(_party, cfg.get_value("qol", "rememorize", {}))   # combat lane (C11-2)
	_status.text = "Loaded."
	_note_24("GAME LOADED.")
	_vm.typewriter = true    # chat 118: as an original load (through the start)
	_rider_n = 1             # chat 120: the wilderness's rider as after an original load
	_rider_at = []
	_rider_away = false
	if _curse_overland_block():
		# Main chat 231: a quick save on Curse's overland (an edge's or a town's menu) loads as the original's own load
		# there: the block's init runs back to that menu (see _load_original's init_waits). Ours showed the walking menu.
		_vm.start(4)
		_after_vm()
	_show()


func _items_from(records: Array) -> Array[GameItem]:
	var items: Array[GameItem] = []
	var names := ItemNames.shared(_game_path)
	for rec in records:
		var it := GameItem.from_record(rec)
		if it.name == "":
			it.name = names.name_of(it)
		items.append(it)
	return items


## A step: the area's on-move script runs first (it can refuse the move, e.g. a locked
## door), then the party moves and the on-step script runs for the new square.
func _try_move(direction: int) -> void:
	if dev_step_hook.is_valid():
		dev_step_hook.call(direction)
	_event_image = null
	_vm.sprite_id = -1   # a step redraws the view: a figure left standing there is gone too
	_message.text = ""
	if _vm.on_overland:
		_overland_move(direction)
		return
	if _vm.ecl != null:
		var map: GeoMap = _maps[_map_index].map
		_sync_position_to_vm(direction)
		# A step ahead: the on-move sees the wall ahead as the last step or turn left it (an
		# arrival's stale value too, chat 61). A step another way (ours' Down) faces it first.
		if direction != _facing:
			_vm.write_byte(EclVM.WALL_AHEAD, map.wall(_pos.x, _pos.y, direction))
		_vm.write_byte(EclVM.MOVEMENT_BLOCK, 0)
		# A step that would leave the map (through an open side or a door on the edge): the
		# area's on-move script sees 0x6DD5 set and moves the party into the next area.
		var next := _pos + DungeonView.DELTA[direction]
		var open := map.wall(_pos.x, _pos.y, direction) == 0 or map.door(_pos.x, _pos.y, direction) != 0
		var off := next.x < 0 or next.y < 0 or next.x >= GeoMap.SIZE or next.y >= GeoMap.SIZE
		_vm.write_byte(EclVM.LEAVING_MAP, 1 if off and open else 0)
		# The original writes the square it stands on to 0x49F0/0x49F1 after the on-move script,
		# unless that left the area (GAME.OVR 0x4199 on-move, 0x41A1 NEW_ECL: the arrival; else
		# 0x41B9-0x41CE): a refused step leaves it the current square (5:3's gate, check 24;
		# 4:21's boat, NO: check 45); a step whose on-move leaves the area keeps the square
		# before (8:16's south edge into the wilderness: check 7; a jump save's step: check 54).
		# Written in _after_vm before _finish_move.
		_step_off_map = off
		_vm.clear_output()
		_step_from = _pos
		# Chat 118 (DOSBox, 3:0 at night, check 46's locked shop door: the on-move script's THE DOOR IS LOCKED.
		# DO YOU WANT TO BREAK IN? types over AREA CAST VIEW ENCAMP SEARCH LOOK, then YES NO): as entry 1's.
		_vm.walk_menu_next = true
		_vm.start(0)
		_pending_move = direction
		_after_vm()
		return
	_finish_move(direction)


## The original's locked doors (door type 2 locked, 3 wizard-locked): a menu of what the
## party can try. 0x6DDE-0x6DE0 hold whether BASH, PICK and KNOCK may still be tried here;
## a step resets them. One try per choice; success opens the door (both sides) and steps
## through it. A door where nothing is left to try turns into a plain wall.
const DOOR_TRY_BASH := 0x6DDE
const DOOR_TRY_PICK := 0x6DDF
const DOOR_TRY_KNOCK := 0x6DE0
const KNOCK := 31


func _locked_door(direction: int) -> void:
	var map: GeoMap = _maps[_map_index].map
	var kind := map.door(_pos.x, _pos.y, direction)
	var any_class := func(c: int) -> bool:
		for m in _party:
			if (m as PartyMember).level_in(c) > 0:
				return true
		return false
	var options := ""
	if _vm.read_byte(DOOR_TRY_BASH) != 0:
		options += "B"
	if _vm.read_byte(DOOR_TRY_PICK) != 0 and any_class.call(6):
		options += "P"
	# A barred door (type 3): Pool's code offers KNOCK to any party with a magic-user (game.json door_knock_any_mage);
	# Curse, Silver Blades and Champions only to a member with Knock memorized, as at type 2 (main chat 320).
	var any_mage: bool = kind == 3 and bool(GameData.game().get("door_knock_any_mage", false))
	if _vm.read_byte(DOOR_TRY_KNOCK) != 0 and (any_class.call(5) if any_mage else _knock_caster() != null):
		options += "K"
	if options == "":
		# Pool makes the side a plain wall; Curse and Silver Blades leave it a door (game.json door_none_keeps; main
		# chat 263: their ChangeBarrierImpassable returns at once), so after a step the menu comes back.
		if not bool(GameData.game().get("door_none_keeps", false)):
			map.set_door(_pos.x, _pos.y, direction, 0)
		_event_after_refused_step()
		return
	_door_options = options + "E"
	_door_side = direction
	# Chat 121 (DOSBox): the text box keeps what it shows (the gate's boulders and hits); the menu is on row 24 only.


var _door_retry := false
var _door_tries := {}   # the tour's tries at each locked door (map,x,y,side)


func _knock_caster() -> PartyMember:
	for m in _party:
		if (m as PartyMember).memorized.has(KNOCK):
			return m
	return null


## A door roll (BASH 0x1695F, PICK 0x16BAA): from the original's dice when a replay runs on them
## (tpseed), so a segment's draws stay in step past a locked door (Combat Chat 18: Player 15's
## p15c7, six d100 for PICK at 2:20 5,7); else the door's own generator, as before.
func _door_die(n: int) -> int:
	return TpDice.between(1, n, "door") if TpDice.on else _door_rng.randi_range(1, n)


func _door_d6(drawn: int) -> int:
	return TpDice.between(1, 6, "door") if TpDice.on else drawn


func _door_choice(c: String) -> void:
	if not _door_options.contains(c):
		return
	var map: GeoMap = _maps[_map_index].map
	var kind := map.door(_pos.x, _pos.y, _door_side)
	var direction := _door_side
	_door_options = ""
	var kept_text := _message.text
	var kept_white := _vm.white_from
	_message.text = ""
	_vm.place_blank = []      # chat 121 (DOSBox, 5:3's gate): the menu's end draws the place line again
	var opened := false
	if c == "E":
		_message.text = kept_text     # chat 121: EXIT leaves the text box as it was (DOSBox, 5:3's gate)
	match c:
		"B":
			# Every member in turn tries (strength, as the open-doors roll), until one does it.
			# With the original's dice (tpseed) each roll is drawn where GAME.OVR 0x1695F draws it: a
			# member whose strength has no chance draws nothing (Combat Chat 18).
			for m in _party:
				var pm := m as PartyMember
				var st := pm.stats[0]
				var ex := pm.strength_exceptional
				var r6 := 0 if TpDice.on else _door_rng.randi_range(1, 6)
				if kind == 3:
					if st == 18 and ex >= 91 and ex <= 99:
						opened = _door_d6(r6) == 1
					elif st == 18 and ex == 100:
						opened = _door_d6(r6) <= 2
					elif st == 19 or st == 20:
						opened = _door_d6(r6) <= 3
					elif st == 21 or st == 22:
						opened = _door_d6(r6) <= 4
					elif st == 23:
						opened = _door_d6(r6) <= 5
					elif st == 24:
						opened = _door_die(8) <= 7
					elif st >= 25:
						opened = true
					else:
						_vm.write_byte(DOOR_TRY_BASH, 0)
				else:
					if st >= 3 and st <= 7:
						opened = _door_d6(r6) == 1
					elif st >= 8 and st <= 15:
						opened = _door_d6(r6) <= 2
					elif st >= 16 and st <= 17:
						opened = _door_d6(r6) <= 3
					elif st == 18 and ex <= 50:
						opened = _door_d6(r6) <= 3
					elif st == 18 and ex <= 99:
						opened = _door_d6(r6) <= 4
					elif st == 18:
						opened = _door_d6(r6) <= 5
				if opened:
					break
		"P":
			_vm.write_byte(DOOR_TRY_PICK, 0)
			if kind == 2:
				for m in _party:
					var pm := m as PartyMember
					if _door_die(100) <= pm.thief_skill(ClassTables.shared(_game_path), 1) and pm.status == 0:
						opened = true
						break
		"K":
			var caster := _knock_caster()
			if caster != null:
				caster.memorized.erase(KNOCK)
				opened = true
	if not opened:
		Speaker.play(Speaker.HIT)    # a door option that fails: GAME.OVR 0x17702 (Combat's sound)
		_show()
		_event_after_refused_step()
		if c == "E" and _message.text == kept_text and kept_white >= 0:
			_vm.white_from = kept_white    # chat 121: the hit lines stay white (DOSBox, 5:3's gate)
			_show()
		return
	map.set_door(_pos.x, _pos.y, direction, 1)
	var next := _pos + DungeonView.DELTA[direction]
	next = Vector2i(posmod(next.x, GeoMap.SIZE), posmod(next.y, GeoMap.SIZE))
	map.set_door(next.x, next.y, (direction + 2) % 4, 1)
	_step_into(next)


## Completes a move once the on-move script has finished without refusing it.
var _step_from := Vector2i(-1, -1)   # where the party stood when the step's on-move script began
var _step_off_map := false           # ... and that step would leave the map
var _arrival_on_move := false        # an arrival's on-move script is paused (a menu) or running
var _arrival_pending := false        # an arrival's init stopped for the player: its square's event follows
var _arrival_after_init := false     # ... and the arrival was a step or NEW_ECL (the on-move script first)


func _finish_move(direction: int) -> void:
	_pending_move = -1
	if _vm.read_byte(EclVM.MOVEMENT_BLOCK) == 255:
		# A stopped step off the map leaves the party in the area: the square it stands on is
		# the previous square, as for any refused step (DOSBox, 4:21 8,15 S, the boat's NO: 15;
		# written in _after_vm).
		_step_off_map = false
		# The on-move script stopped the step. If it moved the party itself (Valjevo's tower
		# stairs: 3,6 south down to 3,8), the square it put them on runs its event, as in
		# the original (lab, chat 13: the audience hall's text comes at once).
		# (Chat 14: where a walking route joins the two squares, _adopt_position_from_vm had
		# started an animated walk there and _pos was still the old square, so the event never
		# ran; whether a route existed depended on the bot's closed steps, which is why the
		# bot's arrival in the audience hall sometimes didn't run it. The move is a jump.)
		var moved_to := Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
		if _vm.ecl != null and _step_from.x >= 0 and moved_to != _step_from and not _vm.on_overland \
				and not _walk_path.is_empty():
			_walk_path.clear()
			_timer.stop()
			_busy = false
			_pos = moved_to
			_facing = (_vm.read_byte(EclVM.PARTY_DIR) & 3) as DungeonView.Dir
			if _held_message != "":
				_message.text = _held_message
				_held_message = ""
		# Chat 48: whether the script moved the party or not, the square it stands on then runs
		# its event: the original runs ECL entry [0x49E5] after every step attempt that loaded no
		# new script (GAME.OVR 0x41A1-0x422D); 8:29 5,8's on-move blocks the step north until the
		# door is found, and each such bump rolls the search's eight d6 again (DOSBox, Player 16).
		if _vm.ecl != null and _step_from.x >= 0 and not _vm.on_overland:
			_step_from = Vector2i(-1, -1)
			_square_kept = false
			_sync_position_to_vm(_facing)
			var keep := _vm.text
			_vm.step_next = true
			_vm.walk_menu_next = true
			_pic_drawn = true     # chat 163: the walking loop sets it after the step, before the square's event
			_view_redrawn_after_move()
			if not _stale_view.is_empty():
				_stale_view_done = true    # DisplayMapView: the moved square's view, the old line (see _stale_view_done)
			_vm.start(1)
			if _vm.text == "" and not _vm.text_changed:
				_vm.text = keep
			_after_vm()
		return
	if _vm.on_overland:
		_overland_step(direction)
		return
	var map: GeoMap = _maps[_map_index].map
	# A wall blocks unless it carries a door.
	if map.wall(_pos.x, _pos.y, direction) > 0 and map.door(_pos.x, _pos.y, direction) == 0:
		Speaker.play(Speaker.HIT)    # a step into a wall: GAME.OVR 0x176FE, heard in DOSBox (Combat's sound)
		_event_after_refused_step()
		return
	if map.wall(_pos.x, _pos.y, direction) > 0 and map.door(_pos.x, _pos.y, direction) >= 2:
		_locked_door(direction)
		return
	# A step off the edge that the area's on-move script didn't turn into a move elsewhere (0x6DD5)
	# comes in on the other side: the original's maps wrap (lab, chat 20: 6:25's cave, west from its
	# west entrance 0,2 the original puts the party at 15,2, in the cave's north half).
	var next := _pos + DungeonView.DELTA[direction]
	next = Vector2i(posmod(next.x, GeoMap.SIZE), posmod(next.y, GeoMap.SIZE))
	_step_into(next)


## The original runs the square's event after every step attempt, a refused one too (GAME.OVR
## 0x41D3-0x422D: the move routine 0x17438, a locked door's menu and its choice included, then ECL
## entry [0x49E5]); chat 48, DOSBox at 8:29 5,8: each bump into the secret door's wall rolls its
## eight d6 again (Player 16). The door menu's case is from the code, not yet seen in DOSBox.
func _event_after_refused_step() -> void:
	if _vm.ecl == null or _vm.on_overland:
		return
	# Main chat 226 (check 921, DOSBox: the ruins' armor at 6.64 3,1, GO UPSTAIRS, NO puts the party back on 3,2 by
	# WRITE_MEM; a bump into 3,2's south wall then runs nothing in the original, ours ran 3,1's armor again): the
	# walking loop redraws the view after every step attempt (GameLoop: ResolveMovement, DisplayMapView), and
	# DisplayMapView reads the square's byte from where the party stands (Talonius' Curse and Pool v1.3 mapview.pas,
	# read only), so the event after a refused step is the square's own, not one a script's move left behind.
	_square_kept = false
	_sync_position_to_vm(_facing)
	_vm.clear_output()
	_vm.walk_menu_next = true
	_pic_drawn = true     # chat 163: a refused step too (the walking loop's pass)
	_view_redrawn_after_move()
	_vm.start(1)
	_after_vm()


## The step itself, once nothing stops it: time passes and the new square's event runs.
func _step_into(next: Vector2i) -> void:
	Speaker.play(Speaker.STEP)    # a step in the 3D view: GAME.OVR 0x16E06 (Combat's sound)
	_vm.write_byte(DOOR_TRY_BASH, 1)
	_vm.write_byte(DOOR_TRY_PICK, 1)
	_vm.write_byte(DOOR_TRY_KNOCK, 1)
	# The original keeps the square left behind at 0x49F0/0x49F1 (lab, chat 10: saves F and
	# G after steps 13,9 -> 13,8 and 13,8 -> 13,9); scripts move the party back to it.
	_vm.write_byte(EclVM.PREVIOUS_X, _pos.x)
	_vm.write_byte(EclVM.PREVIOUS_Y, _pos.y)
	_pos = next
	_pass_time(GameClock.TEN_MINUTES if _searching else GameClock.MINUTE, 1)
	_square_kept = false
	# Combat 220 (every game; DOSBox, Death Knights' dream walk, ECL1.33 0x833E: the on-move's SPRITE_START 98, the red
	# door, and WHISPERS GET LOUDER. before the step; after it the original draws 10,6's room, the text kept: lab
	# combat220 f/v2, w6, w9): the walking loop redraws the map view after ResolveMovement, before the square's event
	# (Talonius' Pool v1.3, Curse, Silver Blades and Pools eclvm.pas GameLoop, read only). Ours kept the on-move's figure.
	_vm.sprite_id = -1
	_event_image = null
	if _vm.ecl != null:
		_sync_position_to_vm(_facing)
		_write_wall_ahead()   # GAME.OVR 0x16E71: the new square's wall
		# Death Knights (game.json step_keeps_text; Combat 212, DOSBox: ECL1.36 11,3 E, STAIRS. GO UP INTO THE TOWER?,
		# YES: the text stays on 12,3, lab combat212 o_w16.png; ours cleared it): the text box is cleared only when the
		# walking menu takes the key (Talonius' Pools of Darkness explore.pas MapMainMenu, read only), not on arrival.
		var keep := _vm.text if bool(GameData.game().get("step_keeps_text", false)) else ""
		_vm.clear_output()
		if keep != "":
			_vm.text = keep
		_vm.walk_menu_next = true   # chat 117: the walking menu stays on row 24 while the square's text types
		# Main chat 264 (DOSBox, Silver Blades save C, ECL1.33's wyrm at 7,7: the original turns PIC 6's frames at
		# each PRESS, ours held the first): the walking loop sets the flag after every step, a plain one too, before
		# the square's event (Talonius' Pool v1.3, Curse and Silver Blades eclvm.pas GameLoop, read only); ours set it
		# only for a refused step or a script's move.
		_pic_drawn = true
		_view_redrawn_after_move()
		_vm.start(1)
		_after_vm()


## Main chat 278 (DOSBox, Silver Blades' ruins, ECL1.32: a step through zone 9's door to 8,15 in zone 3, the dusty
## bier's page): the step script CALLs the refresh with the old zone's sky cell and sets the new zone's (A069: 0x49FE
## from the zone's table) after it; the original's page shows the new zone's green sky, ours the old red until the
## page's own refresh. The walking loop redraws the 3D view after the move script and the move, before the square's
## event (GameLoop: ResolveMovement, DisplayMapView, then the event; Talonius' Pool v1.3, Curse and Silver Blades
## eclvm.pas, read only), and DisplayMapView reads the sky cells as they stand; the place line isn't part of it and
## keeps what the CALL printed (EclVM.place_drawn). So the view's sky goes live here; an arrival's init and on-move
## (NewEclDone: no redraw between them and the event) keep the CALL's sky (chat 121).
func _view_redrawn_after_move() -> void:
	_vm.place_drawn.erase("sky")


var _synced := Vector3i(-1, -1, -1)   # x, y, direction last written to the VM


## A step in the wilderness (see OverlandMap): the band's on-move script may refuse it or
## take the party into the next band; then the map itself decides.
func _overland_move(direction: int) -> void:
	_facing = direction as DungeonView.Dir
	_vm.write_byte(EclVM.PARTY_DIR, direction)
	_vm.write_byte(EclVM.OVERLAND_HEADING, direction * 2)
	_vm.write_byte(EclVM.MOVEMENT_BLOCK, 0)
	if _vm.ecl == null:
		_overland_step(direction)
		return
	_vm.clear_output()
	_vm.walk_menu_next = true    # chat 119: as in a 3D area (see _overland_step)
	_vm.start(0)
	_pending_move = direction
	_after_vm()


func _overland_step(direction: int) -> void:
	var ov := _vm.overland
	var x := clampi(_vm.read_byte(EclVM.OVERLAND_X) + DungeonView.DELTA[direction].x, 0, 15)
	var y := clampi(_vm.read_byte(EclVM.OVERLAND_Y) + DungeonView.DELTA[direction].y, 0, OverlandMap.HEIGHT - 1)
	var v := ov.value(x + ov.band_x(_vm.overland_band), y)
	# Water stops the party; so does the poisoned river until 0x4AA2 is set. Chat 124 (DOSBox, check 33's start at
	# speed 4, 18,20 E, Right): the river's refusal prints THE RIVER'S STENCH DRIVES YOU BACK. on row 24 through
	# 0x709:0xD68 (colour 14, a script DELAY: about 0.9 s, then the walking menu); earlier labs ran at speed 0,
	# where it lasts no time. Open water (0x4E, the coasts) prints nothing (GAME.OVR 0x16F86-0x16FC2).
	# Chat 54 (Player 20's p19c2, 7:26 11,28): a refused step still runs the square's event, with
	# no time passing: GAME.OVR's band move (0x16EE3) leaves the party where it is, and the step
	# routine then runs ECL entry [0x49E5] whether it moved or not (0x4228), as in a 3D area.
	if OverlandMap.water(v) or (OverlandMap.river(v) and _vm.read_byte(0x4AA2) == 0):
		if not OverlandMap.water(v):
			_note_24_wait("THE RIVER'S STENCH DRIVES YOU BACK.", _event_after_river)
		else:
			_event_after_river()
		return
	_vm.write_byte(EclVM.OVERLAND_X, x)
	_vm.write_byte(EclVM.OVERLAND_Y, y)
	# A band step writes the square left behind as a dungeon step does: the map square, which
	# the band doesn't move (lab, chat 20: the original's save after a step in 6:25 held it).
	_vm.write_byte(EclVM.PREVIOUS_X, _vm.read_byte(EclVM.PARTY_X))
	_vm.write_byte(EclVM.PREVIOUS_Y, _vm.read_byte(EclVM.PARTY_Y))
	_pass_time(GameClock.HOUR, 12)
	if _vm.ecl != null:
		_vm.clear_output()
		# Chat 119 (DOSBox, check 127's start, a step onto Phlan's east edge: YOU ARE ON THE EASTERN EDGE OF THE CITY. ...
		# types over CAST VIEW ENCAMP SEARCH LOOK, then NORTH SOUTH BOAT LEAVE): the walking menu stays on row 24.
		_vm.walk_menu_next = true
		_pic_drawn = true     # chat 163: the walking loop's pass
		_vm.start(1)
		_after_vm()


## A refused band step runs the square's event (chat 54), after the river's note when there is one (GAME.OVR 0x16FEE
## prints it before the step routine's ECL call at 0x4228).
func _event_after_river() -> void:
	if _vm.ecl != null:
		_vm.clear_output()
		_vm.walk_menu_next = true
		_pic_drawn = true     # chat 163: the walking loop's pass
		_vm.start(1)
		_after_vm()


## The 3D view's sky colours by the sky cell's value (DS:0x0C26, read in DOSBox; chat 120).
const SKY_COLOURS := [0, 15, 12, 11, 13, 10, 9, 14, 0, 15, 12, 11, 13, 10, 9, 14]
var _sky_table: Array = []


## The sky colours of the loaded game: Pool's above, or the game's own table in START.EXE (game.json start_exe view
## sky_colours; main chat 194, DOSBox check 712: Curse's sewers' green and Tilverton's red are the dark ones).
func _sky_colours() -> Array:
	if _sky_table.is_empty():
		_sky_table = SKY_COLOURS
		# A START.EXE that isn't EXEPACKed (Champions) names the table's place in the file itself (start_exe view
		# sky_colours_file; main chat 274, DOSBox at the Ogre Base: the indoor value 10 draws dark red, Pool's light red).
		var file_at := GameData.ds_offset("view", "sky_colours_file")
		if file_at >= 0:
			var exe := GameData.read_bytes(_game_path.path_join("START.EXE"))
			if exe.size() >= file_at + 16:
				_sky_table = []
				for i in 16:
					_sky_table.append(exe[file_at + i] & 15)
				return _sky_table
		var at := GameData.ds_offset("view", "sky_colours")
		var rules := CreationRules.new()
		if at >= 0 and rules.load_ds(_game_path):
			_sky_table = []
			for i in 16:
				_sky_table.append(rules.ds_byte(at + i))
	return _sky_table


## The wilderness's party mark (chat 120, GAME.OVR 0x2DB87): ICON.DAX's rider, frame _rider_n (DS:0x6DDC, 0..5), which
## steps at each draw of the view in the original: a step, LOOK, ENCAMP and its EXIT, back from VIEW, back from a 3D
## area; SEARCH doesn't (DOSBox, 6:25's band). A load shows frame 1 (the original's counter is 2 after it).
var _rider_n := 1
var _rider_at := []         # [x, y, facing] the frame was drawn for; [] after a load: drawn as it is
var _rider_away := false    # a 3D screen was drawn since: the view is drawn anew on the way back


## A redraw of the wilderness's view in the original (see _rider_n) that ours can't tell from the party's square.
func _rider_step() -> void:
	if _vm.on_overland:
		_rider_n = (_rider_n + 1) % 6


## The wilderness screen's view: the 5x5 squares around the party (kept inside the map) and the party's mark.
func _overland_view() -> Image:
	var ov := _vm.overland
	var x := _vm.read_byte(EclVM.OVERLAND_X) + ov.band_x(_vm.overland_band)
	var y := _vm.read_byte(EclVM.OVERLAND_Y)
	var img := ov.view(x, y, _vm.read_byte)
	var cell := (Vector2i(x, y) - OverlandMap.view_origin(x, y)) * 24
	var at := [x, y, int(_facing)]
	if _rider_away or (not _rider_at.is_empty() and at != _rider_at):
		_rider_n = (_rider_n + 1) % 6
	_rider_away = false
	_rider_at = at
	if ov.rider.size() == 6:
		# Facing south or west the rider is mirrored (0x31FD2: the facing 0/2/4/6 above 3 goes through 0x464:0x15C7).
		var r: Image = ov.rider[_rider_n]
		if _facing == DungeonView.Dir.SOUTH or _facing == DungeonView.Dir.WEST:
			r = r.duplicate()
			r.flip_x()
		img.blend_rect(r, Rect2i(0, 0, 24, 24), cell)
	else:
		for k in range(4, 20):      # no ICON.DAX: a plain mark
			for p in [Vector2i(k, 4), Vector2i(k, 19), Vector2i(4, k), Vector2i(19, k)]:
				img.set_pixelv(cell + p, GameScreen.EGA[15])
	# P151 (Jeremy, 0.1.8; main chat 160, DOSBox at 7:26 16,26 S, YOU SPOT A GROUP OF LIZARD MEN): an encounter's
	# figure is drawn over the map and the rider as in the 3D view (the frame for its distance at the frame's own
	# place), the 88-pixel view's corner 16 pixels into the 120-pixel map: all 469 pixels of sprite 57's frame 1 at
	# the screen's 56,32 at the bands' distance 0. Off the 3D map the figure is always that middle frame (the 3D view's
	# distance 1), whatever the distance, and never becomes a close-up (Talonius' Pool reconstruction, v1.3, read for
	# the rule: its monster display draws distance 2 of its 1-based three off the 3D map). Ours had shown picture 0
	# instead (the same scaly warrior for every wilderness encounter).
	if _vm.sprite_id >= 0 and not _vm.sprite_hidden and CampScreen.monsters_shown():
		var frames := _sprite_frames(_vm.sprite_id)
		if not frames.is_empty() and not (frames[0] as Dictionary).has("vga"):
			# Pools (main chat 307; Talonius' Pools eclmenu.pas, read only): a SPRIT loads only in a dungeon.
			_draw_frame(img, frames[mini(1, frames.size() - 1)], Vector2i(16, 16))
	return img


## A sprite frame (DungeonView.draw_sprite's) on an image, the 3D view's corner at `at`: 0 is clear, 13 black.
static func _draw_frame(img: Image, frame: Dictionary, at: Vector2i) -> void:
	var w: int = frame["w"]
	var h: int = frame["h"]
	var corner := at + Vector2i(int(frame["x"]) * 8, int(frame["y"]) * 8)
	var data: PackedByteArray = frame["px"]
	for y in h:
		for x in w:
			var c := data[y * w + x]
			var p := corner + Vector2i(x, y)
			if c == 0 or p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height():
				continue
			img.set_pixelv(p, GameScreen.EGA[0 if c == 13 else c])


func _overland_place() -> String:
	var x := _vm.read_byte(EclVM.OVERLAND_X) + _vm.overland.band_x(_vm.overland_band)
	return "%d,%d %s %s" % [x, _vm.read_byte(EclVM.OVERLAND_Y), "NESW"[_facing], GameClock.text(_vm)]


func _sync_position_to_vm(direction: int, keep_square: bool = false) -> void:
	var map: GeoMap = _maps[_map_index].map
	_vm.write_byte(EclVM.PARTY_X, _pos.x)
	_vm.write_byte(EclVM.PARTY_Y, _pos.y)
	_vm.write_byte(EclVM.PARTY_DIR, direction)
	var raw := OriginalSave.raw_facing_cell()
	if raw >= 0 and _vm.mem[EclVM.VIEW_3D] != 0:
		_vm.mem[raw] = (direction & 3) * 2     # Pools: the 3D facing is the raw one doubled; the area map keeps its own
	# Main chat 191: on Curse's overland map (0x4BE6 = 0) no map is up: the square's byte stays as loaded (check 704).
	var kept := _square_kept and _vm.read_byte(EclVM.PARTY_X) == _pos.x and _vm.read_byte(EclVM.PARTY_Y) == _pos.y
	# Main chat 225 (check 902, Combat Chat 129, DOSBox: 4.35's init puts the party at 10,1 by WRITE_MEM after a lost
	# fight at 4.32's 1,1, then the cell's camp: the save keeps 1,1's byte, 147; Talonius' Curse NewEclDone, read only,
	# reads it before the init, and camp and save never read it again): with game.json camp_keeps_square a camp's or a
	# save's sync leaves the byte as it is (keep_square).
	if keep_square and GameData.game().get("camp_keeps_square", false):
		kept = true
	if not (_overland_flag_game() and _vm.mem[EclVM.VIEW_3D] == 0) and not kept:
		_vm.write_byte(EclVM.SQUARE_INFO, 0 if _no_map else map.flag(_pos.x, _pos.y))
	# Not the wall ahead (0xC04E, DS 0x6AB0): the original writes it only on a step, a turn, CALL
	# 0xC01E / 0xC018 and a load (chat 61, _write_wall_ahead); an arrival, a script's jump and a
	# fight leave the last step's value.
	_synced = Vector3i(_pos.x, _pos.y, direction)


## The wall ahead (ECL 0xC04E, DS 0x6AB0) from the square the party stands on, facing as it faces,
## on the map up now. Chat 61 (GAME.OVR): written only by a step (0x16E71: the new square's wall; at
## an edge the coordinates wrapped on the map being left), a turn (0x171AE, 0x171F5, 0x1723A), CALL
## 0xC01E (0x8F33) and CALL 0xC018 in a 3D area (0x3B12), and read back from a save; an arrival
## (NEW_ECL, 0x3EFA), a script's jump (0xC04B-0xC04D written) and a fight leave the last value (the
## original's saves: check 49's boat to New Phlan keeps the band's 1, 2:20's patrol (checks 71-73)
## the 0 of the step before the patrol moved the party). Readers: 3:0's night locked door (0x997E),
## 5:5's hedge, 6:1's pen (chat 16: the pen's wall after the step onto 6,9 N), 7:17's camp.
func _write_wall_ahead() -> void:
	if _vm.ecl == null or _vm.on_overland or _maps.is_empty():
		return
	var map: GeoMap = _maps[_map_index].map
	_vm.write_byte(EclVM.WALL_AHEAD, map.wall(_pos.x, _pos.y, _facing))


## For the VM's CALL 0xC01E / 0xC018: the wall at x, y facing d on the map the script has up (a
## LOAD_AREA_MAP takes effect at once, as for _script_square_info).
func _script_wall(x: int, y: int, d: int) -> int:
	if _maps.is_empty():
		return 0
	var i := _map_index
	if not _vm.on_overland and not _vm.area_map.is_empty() and int(_vm.area_map[0]) < 127 \
			and _vm.area_map != _area_map_seen:
		for k in _maps.size():
			if _maps[k].id == int(_vm.area_map[0]):
				i = k
				break
	return _maps[i].map.wall(x, y, d)


## Scripts can move the party (a guided tour, a trap door): adopt what they wrote.
## A target reachable on foot is walked to step by step, as the original does; anything
## else is a jump.
## A script that loads another map of the area part way through (Kuto's Well: down the rungs
## to the catacombs, LOAD_AREA_MAP 32; up again, 29) moves the party onto that map, as an
## area's init does (_enter_script).
func _follow_area_map() -> void:
	if _vm.on_overland or _vm.area_map.is_empty() or _vm.area_map == _area_map_seen:
		return
	_area_map_seen = _vm.area_map.duplicate()
	if int(_vm.area_map[0]) >= 127:
		return
	for i in _maps.size():
		if _maps[i].id == int(_vm.area_map[0]):
			if i != _map_index:
				_map_index = i
				_vm_map = i
				_walls_for = -1
				_jump_next = true
			return


var _area_map_seen := []
var _area_last: Image = null     # the AREA map as last drawn (held over a Curse arrival's init, main chat 247)


## The square's info byte for the VM's redraw (CALL 0x2C90). A LOAD_AREA_MAP takes effect at once in the original:
## Kuto's Well's climb up (8:29 0xA26A: LOAD_AREA_MAP 29, then 0x2C90, then the search entry on the square's event)
## reads the well's square on the street map and asks DO YOU WANT TO CLIMB DOWN (Player 17, p16d1). Ours follows the
## map only when the script stops, so it read the catacombs' square under it (event 16: "YOU ARE JUST EAST OF KUTO'S
## WELL." and no question).
func _script_square_info(x: int, y: int) -> int:
	if _maps.is_empty():
		return 0
	var i := _map_index
	if not _vm.on_overland and not _vm.area_map.is_empty() and int(_vm.area_map[0]) < 127 \
			and _vm.area_map != _area_map_seen:
		for k in _maps.size():
			if _maps[k].id == int(_vm.area_map[0]):
				i = k
				break
	return _maps[i].map.flag(x, y)


func _adopt_position_from_vm() -> void:
	var now := Vector3i(_vm.read_byte(EclVM.PARTY_X), _vm.read_byte(EclVM.PARTY_Y), _vm.read_byte(EclVM.PARTY_DIR))
	var redrawn := _vm.view_redrawn or _vm.running_entry == 4   # an area's init: the area is drawn after it
	var script_drew := _vm.view_redrawn
	if script_drew:
		_init_line_facing = []
	_vm.view_redrawn = false
	if redrawn:
		_stale_view = []
	if now == _synced or _vm.state == EclVM.State.NEW_ECL or _vm.redraw_pending:
		return   # (redraw_pending: the move shows when CALL 0x2C90 runs, after its text has typed; main chat 109)
	var moved := now.x != _synced.x or now.y != _synced.y
	var turned := now.z != _synced.z and now.z < 4
	if turned and not moved and not script_drew and _vm.running_entry == 4 and _mode == Mode.WALK \
			and _vm_map == _map_index and not _vm.on_overland and EclScript.rule("init_turn_keeps_line") \
			and now.x < GeoMap.SIZE and now.y < GeoMap.SIZE:
		var shown: int = int(_init_line_facing[0]) if not _init_line_facing.is_empty() \
				and _init_line_facing[1] == [_pos, _facing, _map_index] else int(_facing)
		_init_line_facing = [shown, [_pos, now.z as DungeonView.Dir, _map_index]]
	_synced = now
	if moved and not _vm.on_overland:
		_square_kept = true
	if now.x >= GeoMap.SIZE or now.y >= GeoMap.SIZE:
		return
	var target := Vector2i(now.x, now.y)
	var walk := moved and not _jump_next and _mode == Mode.WALK and _vm_map == _map_index
	if (moved or turned) and not redrawn and _mode == Mode.WALK and _vm_map == _map_index and not _vm.on_overland:
		# No redraw in the script: the old square stays on screen (see _stale_view). (_jump_next can be left over
		# from the last area entry, which its init's redraw already covers.)
		_jump_next = false
		if _stale_view.is_empty():
			_stale_view = [_pos, _facing]
			_stale_view_done = false
			_stale_status = _status_shown_now()
			if _vm.start_status.size() == 3 and not _vm.place_drawn.has("status"):
				# Main chat 281 (DOSBox, Silver's save G, the minotaurs at 5,12, LEAVE: the script moves the party
				# back and restores 0x4CFD-E before YOU LEAVE.'s page, under "50,49 N" still; 50,50 after the page's
				# redraw): the line as drawn before the script, not the cells it has written since.
				_stale_status = _vm.start_status
			_stale_line_done = false
		if moved:
			_pos = target
		if turned:
			_facing = now.z as DungeonView.Dir
		_stale_at = [_pos, _facing, _map_index]
		return
	_jump_next = false
	# Death Knights (game.json script_moves_jump; Combat 212, DOSBox lab combat212/film/fight2.mkv, two looks: ECL1.36's
	# two CALL 0xC01E steps with no redraw between, 2,8 to 4,8, show 4,8 at the next redraw): a jump, never a walk
	# found round the walls (ours went 3,8 E, 3,9 S, 4,9 E, 4,8 N, squares the script never visits).
	if walk and bool(GameData.game().get("script_moves_jump", false)):
		walk = false
	if walk:
		var path := _find_path(_pos, target)
		# P157 (Jeremy, 0.1.8, 6:28's walk back from the dinner, 0x9B0E: a step, CALL 0x2C90, DELAY, ten times): a one-square
		# move is drawn at once, as the original's redraw does; the text above stays up. Ours walked it as a 0.22 s step with
		# the text hidden till it arrived, so the dinner's last line went off and came back at every step.
		if path.size() > 2:
			_walk_path = path.slice(1)
			_walk_final_dir = now.z if turned else _facing
			_busy = true
			_timer.start(WALK_STEP_SECONDS)
			return
	if moved:
		_pos = target
	if turned:
		_facing = now.z as DungeonView.Dir


## Shortest walk between two squares (walls stop you unless they carry a door).
## Lab (PlayBot): event codes whose squares walks keep off unless they are the goal (explore's
## skipped events: Yarash's pyramid's teleporter beside the dial, chat 12).
var avoid_events := {}
## ... and the area ("file:block") they belong to: event numbers are the area's own, so another
## area's squares with those numbers are walked as usual (chat 32: a training trip from 2:9's
## explore found no way off New Phlan's dock, events 2, 3 and 6 round it).
var avoid_area := ""
## True while the bot travels between areas: with no way round the avoided squares, walk through.
var avoid_fallback := false
## Dev (the bot): squares of an area that move the party elsewhere in it when stepped on (the
## pyramid's teleports), "file:block" -> {square: where it lands}; the path finder walks through
## them. Empty in play.
var warps := {}


func _find_path(from: Vector2i, to: Vector2i, keep_off := true) -> Array[Vector2i]:
	var map: GeoMap = _maps[_map_index].map
	var avoiding := keep_off and not avoid_events.is_empty() and avoid_area == "%d:%d" % [_vm_file, _vm_block]
	var came := {from: from}
	var queue: Array[Vector2i] = [from]
	var warp: Dictionary = warps.get("%d:%d" % [_vm_file, _vm_block], {})
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == to:
			break
		if cur != from and warp.has(cur):
			# Stepping on it lands elsewhere: go on from there (the walk finds its path again).
			var dst: Vector2i = warp[cur]
			if not came.has(dst):
				came[dst] = cur
				queue.append(dst)
			continue
		for d in 4:
			if map.wall(cur.x, cur.y, d) > 0 and map.door(cur.x, cur.y, d) == 0:
				continue
			if _refused.has("%d:%d,%d,%d" % [_map_index, cur.x, cur.y, d]):
				continue
			var nxt: Vector2i = cur + DungeonView.DELTA[d]
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= GeoMap.SIZE or nxt.y >= GeoMap.SIZE or came.has(nxt):
				continue
			if nxt != to and avoiding and avoid_events.has(map.flag(nxt.x, nxt.y) & 127):
				continue
			came[nxt] = cur
			queue.append(nxt)
	var path: Array[Vector2i] = []
	if not came.has(to):
		# Travelling, with no way round the avoided squares: through them, not no way at all.
		return _find_path(from, to, false) if avoiding and avoid_fallback else path
	var p := to
	while p != from:
		path.push_front(p)
		p = came[p]
	path.push_front(from)
	return path


func _on_timer() -> void:
	if not _walk_path.is_empty():
		# One step of a script-driven walk: face the way you go, then step.
		var next: Vector2i = _walk_path.pop_front()
		var delta := next - _pos
		var d := DungeonView.DELTA.find(delta)
		if d >= 0:
			_facing = d as DungeonView.Dir
		_pos = next
		if _walk_path.is_empty():
			_facing = _walk_final_dir as DungeonView.Dir
			_sync_position_to_vm(_facing)
			_busy = false
			if _held_message != "":
				_message.text = _held_message
				_held_message = ""
			if _vm.state == EclVM.State.WAIT:
				_busy = true
				_hold_started = Time.get_ticks_msec()
				_timer.start(_script_delay())
		else:
			_timer.start(WALK_STEP_SECONDS)
		_show()
		_type_ahead_go()
		return
	# End of a script DELAY: an approaching figure that has arrived becomes its portrait.
	_busy = false
	if _vm.sprite_id >= 0 and _vm.sprite_distance == 0 and not _vm.on_overland and not _vm.figure_kept:
		_event_image = _event_picture(_vm.sprite_head, _vm.sprite_picture)
		_vm.sprite_id = -1
	_vm.resume()
	_after_vm()
	_show()
	_type_ahead_go()


## The DOS keyboard's extended keys (sent as 0 then this scan code) by ours' key.
const DOS_SCANS := {KEY_UP: 0x48, KEY_DOWN: 0x50, KEY_LEFT: 0x4B, KEY_RIGHT: 0x4D, KEY_HOME: 0x47, KEY_END: 0x4F,
	KEY_PAGEUP: 0x49, KEY_PAGEDOWN: 0x51, KEY_INSERT: 0x52, KEY_DELETE: 0x53, KEY_F1: 0x3B, KEY_F2: 0x3C, KEY_F3: 0x3D,
	KEY_F4: 0x3E, KEY_F5: 0x3F, KEY_F6: 0x40, KEY_F7: 0x41, KEY_F8: 0x42, KEY_F9: 0x43, KEY_F10: 0x44}


## A plain key's DOS character (-1: a key that types nothing, e.g. Shift).
static func _dos_char(ev: InputEventKey) -> int:
	match ev.keycode:
		KEY_ENTER, KEY_KP_ENTER:
			return 13
		KEY_ESCAPE:
			return 27
		KEY_BACKSPACE:
			return 8
		KEY_TAB:
			return 9
	if ev.keycode >= KEY_KP_0 and ev.keycode <= KEY_KP_9:
		return 48 + ev.keycode - KEY_KP_0
	return ev.unicode if ev.unicode > 0 and ev.unicode < 127 else -1


const INPUT_END := -2    # _input_char: ends the typed answer
const INPUT_BACK := -3   # _input_char: takes back the last character
## Alt+letter and Alt+digit: the DOS keyboard's scan codes (sent as 0, then the scan code).
const ALT_SCANS := {KEY_Q: 0x10, KEY_W: 0x11, KEY_E: 0x12, KEY_R: 0x13, KEY_T: 0x14, KEY_Y: 0x15, KEY_U: 0x16,
	KEY_I: 0x17, KEY_O: 0x18, KEY_P: 0x19, KEY_A: 0x1E, KEY_S: 0x1F, KEY_D: 0x20, KEY_F: 0x21, KEY_G: 0x22,
	KEY_H: 0x23, KEY_J: 0x24, KEY_K: 0x25, KEY_L: 0x26, KEY_Z: 0x2C, KEY_X: 0x2D, KEY_C: 0x2E, KEY_V: 0x2F,
	KEY_B: 0x30, KEY_N: 0x31, KEY_M: 0x32, KEY_1: 0x78, KEY_2: 0x79, KEY_3: 0x7A, KEY_4: 0x7B, KEY_5: 0x7C,
	KEY_6: 0x7D, KEY_7: 0x7E}


## Chat 129 (DOSBox, 3:0's tavern wager, HOW MANY PLATINUM PIECES WILL YOU WAGER?, at speed 4): what a key does in a
## script's typed answer. The original's reader takes the extended keys' second byte, the scan code, as a character:
## Left types K, Right M, Up H, Down P, Home G, End O, PgUp I, PgDn Q, Insert R, Delete S, F1 ';', F10 D; Alt+B '0',
## Alt+N '1', Alt+1 'X' (shown in capitals), Alt+A (0x1E) nothing. Enter, Escape, Ctrl+M and Ctrl+[ end the answer;
## Backspace and Ctrl+H take back a character; Tab, Ctrl+A, Ctrl+V and other control codes type nothing. Typing past
## the field's length does nothing. Ours' LineEdit moved its caret on the arrows, pasted, selected and undid.
## Chat 130 (DOSBox, the same wager; the reader is START.EXE 0x7ABB-0x7B8A): it reads with the get-key 0x899:0x59 (an
## extended key gives 0, skipped, then its scan code) and takes only characters 0x20 to 0x7A ('{', '|', '}', '~'
## nothing; '`' is taken); 8 takes back, 13 and 27 end it; the answer is put in capitals at the end. The extended keys
## with Shift, Ctrl or Alt give the BIOS's other scan codes: Shift+F1 T, Shift+F10 ']'; Ctrl+Left S, Ctrl+Right T,
## Ctrl+End U, Ctrl+PgDn V, Ctrl+Home W; Alt+F1 H to Alt+F10 Q; Ctrl+PgUp (0x84), Ctrl / Alt with Up, Down, Insert,
## Delete, Alt with the arrows, Home, End, F11 and F12: nothing. Ctrl+F1-F10 (0x5E-0x67) aren't measurable in DOSBox
## (its own keys; Ctrl+F3 typed '`'): the BIOS's values. Ours typed '~' and the others' plain codes or nothing.
## Returns the character, INPUT_END, INPUT_BACK, or -1 (nothing).
static func _input_char(ev: InputEventKey) -> int:
	var c := _input_byte(ev)
	return c if c < 0 or (c >= 0x20 and c <= 0x7A) else -1


## The F-keys' BIOS scan codes with Shift, Ctrl and Alt (plain: DOS_SCANS); Ctrl with the grey keys.
const F_KEYS := [KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10]
const CTRL_SCANS := {KEY_LEFT: 0x73, KEY_RIGHT: 0x74, KEY_END: 0x75, KEY_PAGEDOWN: 0x76, KEY_HOME: 0x77, KEY_PAGEUP: 0x84}


## Main chat 161 (DOSBox at 6:1, the walking screen and BUY PASS, End End then the key): the other extended keys the
## original's BIOS types light the first member there, as PgUp / PgDn / Ins / Del (WALK_FIRST_MEMBER_KEYS,
## MENU_FIRST_MEMBER_KEYS): F1-F10 alone or with Shift, Ctrl or Alt, Alt with a letter or a top-row digit, and Ctrl with
## Left, Right, Home, End, PgUp or PgDn. Ctrl+Up, Alt+Up and Ctrl+A do nothing (no code in that BIOS, or a control
## code). Kept from it: ours' F2 / F3 (QUICK SAVE / LOAD) and, in a lab run, the lab's F4 / F9.
func _ext_first_member_key(ev: InputEventKey) -> bool:
	if ev == null:
		return false
	var k := ev.keycode
	var plain := not (ev.shift_pressed or ev.ctrl_pressed or ev.alt_pressed)
	if k >= KEY_F1 and k <= KEY_F10:
		if plain and (k in [KEY_F2, KEY_F3] or (lab_keys and k in [KEY_F4, KEY_F9])):
			return false
		return true
	if ev.alt_pressed and not ev.ctrl_pressed:
		return KeyBurst.ALT_SCANS.has(k) or (k >= KEY_0 and k <= KEY_9)
	if ev.ctrl_pressed and not ev.alt_pressed:
		return CTRL_SCANS.has(k)
	return false


static func _input_byte(ev: InputEventKey) -> int:
	var k := ev.keycode
	var f := F_KEYS.find(k)
	if ev.alt_pressed and not ev.ctrl_pressed:
		if f >= 0:
			return 0x68 + f
		if DOS_SCANS.has(k):
			return -1   # Alt+arrow, Home, End, PgUp, PgDn, Insert, Delete: the enhanced keyboard's codes, dropped
		return ALT_SCANS.get(k, -1)
	if ev.ctrl_pressed:
		match k:
			KEY_M, KEY_BRACKETLEFT:
				return INPUT_END
			KEY_H:
				return INPUT_BACK
		if f >= 0:
			return 0x5E + f
		return CTRL_SCANS.get(k, -1)
	if f >= 0 and ev.shift_pressed:
		return 0x54 + f
	if DOS_SCANS.has(k):
		return DOS_SCANS[k]
	match _dos_char(ev):
		13, 27:
			return INPUT_END
		8:
			return INPUT_BACK
	return _dos_char(ev)


## Chat 128: the view's redraw after a walking-screen turn or step (see _redraw_until).
func _redrawing() -> bool:
	return Time.get_ticks_msec() < _redraw_until


func _redraw_hold(ms: int) -> void:
	if _keys_replay or WalkPace.fast():     # P119: SETTINGS' WALK PACE FAST, no hold (the pace before chat 128)
		return
	var real := int(ms / Engine.time_scale)
	_redraw_until = Time.get_ticks_msec() + real
	_redraw_gen += 1
	var gen := _redraw_gen
	get_tree().create_timer(real / 1000.0, true, false, true).timeout.connect(func() -> void:
		if gen == _redraw_gen:
			_redraw_until = 0
			_type_ahead_go())


## P156 (Jeremy, 2026-11-27 20:04, QoL; SETTINGS' TEXT SKIP, off in every lab run): a key or click during a script
## text's timed hold (its typing time and DELAY: the WAIT state, no scripted walk) ends the hold at once, the key used up;
## not in the hold's first TextSkip.SKIP_FLOOR_MS, nor a held key's repeat (those wait as the original's keys do).
func _text_skip(event: InputEvent) -> bool:
	if not _walk_path.is_empty() or _vm.state != EclVM.State.WAIT or _timer.is_stopped() \
			or (_ending != null and _ending.visible) or not TextSkip.on():
		return false
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.echo or k.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK, KEY_NUMLOCK]:
			return false
	elif not (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return false
	if Time.get_ticks_msec() - _hold_started < TextSkip.SKIP_FLOOR_MS:
		return false
	if lab_keys:
		print("   text skip after %d ms" % (Time.get_ticks_msec() - _hold_started))
	_timer.stop()
	_on_timer()
	return true


## A key typed while the walking screen is busy; the hand-off works out what the original's reader takes from them all.
func _type_ahead_add(ev: InputEventKey) -> void:
	var ext := DOS_SCANS.has(ev.keycode)
	if not ext and _dos_char(ev) < 0:
		return   # no key in the BIOS buffer (Shift, Ctrl, ...): the original never sees it
	if _type_ahead == null:
		_type_ahead_ext = ext
	_type_ahead = ev


## Chat 127 (START.EXE's get-key 0x899:0x59, DOSBox at speed 4, Rolf's approach): the original's reader takes one
## character (ReadKey); if it isn't 0 it reads every key still waiting and keeps the last byte; if it is 0 (an extended
## key) the caller reads again for the scan code, and that read keeps the last byte the same way. So a burst's FIRST
## key decides plain or extended and its LAST byte the value: Down then Enter is an extended key with scan 0x0D
## (nothing: PRESS not answered); Enter then Down is the character 0x50, 'P' (PRESS's letter: answered). One kind
## throughout is simply the last key (chat 120's "E I": IGNORE CAVE). Null: an extended scan code no key has.
func _dos_burst(first_ext: bool, last: InputEventKey) -> InputEventKey:
	var last_ext := DOS_SCANS.has(last.keycode)
	if first_ext == last_ext:
		return last
	var e := InputEventKey.new()
	e.pressed = true
	if not first_ext:
		var scan: int = DOS_SCANS[last.keycode]
		e.keycode = scan as Key   # the scan code as a character: Godot's keycode for an ASCII capital is its code
		e.unicode = scan
		return e
	var c := _dos_char(last)
	for k in DOS_SCANS:
		if DOS_SCANS[k] == c:
			e.keycode = k
			return e
	return null


## The key typed during the DELAY (P90): acted on once the script has ended on the walking screen, or by the menu
## or page the script stops at (chat 120, DOSBox: 6:25's dragon text, E typed while it types: ENTER CAVE IGNORE CAVE
## takes it, YOU ENTER THE CAVE.; "E I": IGNORE CAVE, the last key; 8:16's YOU SENSE AN ANTI-MAGIC SHELL ..., Enter
## while it types: its PRESS page goes on to the walking menu). An INPUT still drops it.
func _type_ahead_go() -> void:
	if _type_ahead == null or _busy or _redrawing():
		return
	var ev := _dos_burst(_type_ahead_ext, _type_ahead)
	_type_ahead = null
	if ev == null:
		return
	if _mode == Mode.WALK and _vm.state == EclVM.State.INPUT and _typed.visible:
		# Chat 124 (DOSBox, 3:0's tavern wager at speed 4, keys typed while HOW MANY PLATINUM PIECES ... types): the
		# typed answer starts with the key: "1" shows 1 in the field, "12" only 2 (the last key), "1 Enter" and Escape
		# end the empty answer (asked again). Ours dropped it.
		var c := _input_char(ev)   # chat 129: an extended key types its scan code here too
		if c == INPUT_END:
			_on_typed(_typed.text)
		elif c >= 32:
			_typed.text = String.chr(c)
			_typed.caret_column = _typed.text.length()
			_show()
		return
	if _mode == Mode.WALK and (_vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.MENU] or _pic_missing) \
			and _door_options == "" \
			and not (_shop.visible or _sheet.visible or _combat.visible or _treasure.visible or _camp.visible \
			or _temple.visible or _party_menu.visible or _battle_begins):
		_unhandled_input(ev)


## P104 (Jeremy, QoL): the pace of a script text's pauses, as the original's at game speed 4 (the lab's speed:
## 40 ms a character typed, then 0.9 s for a DELAY), whatever the game speed is set to.
const TEXT_SPEED := 4


## A script DELAY: the original waits game speed x 225 ms, no key (GAME.OVR 0x3465, opcode 0x3A,
## START.EXE 0x709:0xDBE). A Timer can't start at 0, hence the floor.
func _script_delay() -> float:
	# The original types a script's text at game speed x 10 ms a character (Pool: START.EXE 0x7782; Curse x 3 ms:
	# Talonius' Curse textrend.pas, read only; game.json "typing_ms"), then DELAY waits speed x 225 ms (0x709:0xDBE).
	# P176 (Jeremy, 2026-12-11, (a)): ours types the text printed before this wait letter by letter over its typing
	# time, as the original (main chat 245, DOSBox frames: data/c245/p176), _typing; the rest of the wait as before
	# (P104, main chat 107: Mendor's library's books, DOSBox).
	var chars := _vm.delay_chars if _vm.state == EclVM.State.WAIT and not _vm._enc_waited else 0
	var per := _char_seconds()
	# Combat 220 (Death Knights, game.json delay_ms; DOSBox, lab combat220: the High Clerist's Tower's tour, a DELAY a
	# step, 0.55 s apart at game speed 0 and 5; Talonius' Pools eclvm.pas EclDelay, read only: Delay(600)): the DELAY is
	# a fixed pause; the text before it types at its own speed as below.
	var fixed_ms: int = int(GameData.game().get("delay_ms", 0))
	if fixed_ms > 0 and _vm.state == EclVM.State.WAIT and not _vm._enc_waited and not _vm.typing_wait:
		if chars > 0:
			_start_typing(chars, TEXT_SPEED * per)
		return TEXT_SPEED * chars * per + fixed_ms / 1000.0
	# P104 (Jeremy, 2026-11-23 07:33, QoL): the game speed never shortens a text's pause; text stays readable.
	# A pause that holds a text up (its typing time, a DELAY after it, BOTH SIDES WAIT.) runs at TEXT_SPEED,
	# whatever SETTINGS says; a DELAY with no text before it (a figure walking up) keeps the game speed.
	if _vm.typing_wait and _vm.menu_wait:
		# P120 B (Jeremy, 2026-11-26 10:42): before a menu, a question, an input or the walking menu the text stays up under
		# it, so its typing time follows the game speed, as the original's (main chat 144, DOSBox at the ghouls, 44
		# characters: speed 1 0.49 s, speed 4 1.1 s, speed 0 at once; ours had held speed 4's 1.36 s at every speed).
		_start_typing(chars, CampScreen.speed * per)
		return maxf(CampScreen.speed * chars * per, 0.001)
	if _vm.typing_wait:      # a PRINT_CLEAR over a text not yet seen: its typing time only (no DELAY)
		_start_typing(chars, TEXT_SPEED * per)
		return maxf(TEXT_SPEED * chars * per, 0.001)
	if _vm.state == EclVM.State.WAIT and _vm._enc_waited:
		return TEXT_SPEED * (0.225 + EclVM.typed_chars("BOTH SIDES WAIT.") * per)
	if chars > 0:
		_start_typing(chars, TEXT_SPEED * per)
		return TEXT_SPEED * (0.225 + chars * per)
	return maxf(CampScreen.speed * 0.225, 0.001)


## A typed character's time at game speed 1, in seconds: game.json "typing_ms" (Curse 3), else Pool's 10.
func _char_seconds() -> float:
	return float(GameData.game().get("typing_ms", 10)) / 1000.0


## P176: the text box's last `n` typed characters (EclVM.typed_chars: all but spaces) appear one every `each` seconds
## from now (_draw_screen hides those not yet due; _process redraws as each falls due).
var _typing_n := 0
var _typing_each := 0.0
var _typing_time := 0.0          # game time since the typing began (the hold's Timer counts game time too)
var _typing_shown := -1


func _start_typing(n: int, each: float) -> void:
	_typing_n = n if each > 0.0 else 0
	_typing_each = each
	_typing_time = 0.0
	_typing_shown = -1


## The typed characters still hidden (0 once the text is all up, or when the wait has ended early: a key, TEXT SKIP).
func _typing_hidden() -> int:
	if _typing_n <= 0:
		return 0
	if not _busy or _vm.state != EclVM.State.WAIT or _timer.is_stopped():
		_typing_n = 0
		return 0
	var due := int(_typing_time / _typing_each) + 1
	if due >= _typing_n:
		_typing_n = 0
		return 0
	return _typing_n - due


func _process(delta: float) -> void:
	if _typing_n > 0:
		_typing_time += delta
		var h := _typing_hidden()
		if h != _typing_shown:
			_typing_shown = h
			if _mode == Mode.WALK and not dev_no_draw and _screen != null and _screen.visible:
				_draw_screen()


## The wrapped lines with their last `hidden` typed characters blanked (the layout stays the whole text's, as the
## original's printer wraps a word before typing it).
static func _hide_typed(lines: PackedStringArray, hidden: int) -> PackedStringArray:
	var out := lines.duplicate()
	var i := out.size() - 1
	while hidden > 0 and i >= 0:
		var l: String = out[i]
		var k := l.length()
		while hidden > 0 and k > 0:
			k -= 1
			if l[k] != " ":
				hidden -= 1
		out[i] = l.left(k)
		i -= 1
	return out


## Shows what a script run produced and carries on with whatever it was waiting for.
func _after_vm() -> void:
	if _vm.keys_dropped:
		_vm.keys_dropped = false
		_type_ahead = null      # Curse: a picture loaded drops the keys typed ahead (EclVM.keys_dropped)
	if _load_chain and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		_load_chain = false      # the loaded block's init (and its NEW_ECLs) came to rest (main chat 191)
	_follow_area_map()
	if _automap.full_open and _vm.state not in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR, EclVM.State.NEW_ECL]:
		# P109 (Jeremy): a script's text, menu or fight (a random encounter) closes the full map, so what it asks
		# is seen before a key answers it (the map took no keys: C started the battle unseen). Our QoL.
		_automap.full_open = false
		_automap.queue_redraw()
	if not _vm.npc_requests.is_empty():
		_add_npcs()
	if _vm.party_changed:
		_vm.party_changed = false
		for m in _party:
			m.recalculate(_types)
	if _vm.minutes_passed > 0:
		_show_time_news(SpellCaster.pass_time(_party, _vm.minutes_passed))
		_vm.minutes_passed = 0
	if _vm.text_changed:
		# PRINT_CLEAR "" clears the box, as between the stops of Rolf's tour.
		_message.text = _vm.text
		_vm.text_changed = false
		_automap.note_text(_vm.text, _pos, int(_facing))     # P236 (combat lane): a secret door found marks the maps
	if _vm.sprite_started:
		# Main chat 246 (DOSBox, check 1277: the Pit's 6,14 with the AREA map up, the giant slugs' SPRITE_START, then
		# EVADE: the figure on the 3D view and the 3D view after, frames a3-a5; Talonius' Curse eclmenu.pas DisplayMonster
		# and Pool v1.3's the same, read only): a monster figure's first draw turns the AREA map off. Ours kept the map.
		_vm.sprite_started = false
		_area_view = false
	if _vm.box_ends_big:
		# Curse's CLEAR_BOX (EclVM.box_ends_big; main chat 281): the frame drawn over a full-screen picture ends it.
		_vm.box_ends_big = false
		if _big_pic() >= 0:
			_loaded_pic = -1
			_event_image = null
	if _vm.picture >= 0:
		# ALTER PICS' PORTRAITS doesn't hide an event's picture (main chat 106, DOSBox: 3:8's clerk shows her portrait
		# with it off and on; its flag DS:0x49F5 is read only by the VIEW page, GAME.OVR 0x21530, for the member's
		# own portrait). Ours had hidden every head picture with it off (a save with 0x49FF = 0: the Player's).
		if _vm.picture == 255 and _event_image != null and not _vm.on_overland:
			_pic_drawn = true     # chat 163: taking a picture down redraws the view and sets the flag (see _pic_drawn)
		_event_image = null if _vm.picture == 255 else _event_picture(_vm.picture_head, _vm.picture)
		# Main chat 195 (DOSBox, lab data/c195/ck46: the Wizard's Tower's init, ECL5.51 9965, draws PICTURE 51 before
		# "YOU HAVE COME OUT INTO THE COURTYARD"): a picture ends a Curse arrival's held view (ours kept the ramp).
		_arrival_held = null
		if _event_image != null and _vm.picture_head == 255 and EclVM.anim_request_cell() >= 0 \
				and _vm.read_var(EclVM.anim_request_cell()) != 0:
			_start_tint()
		_loaded_pic = _vm.picture      # Curse's overland: the village picture (80) shows the walking layout
		_vm.picture = -1
	if not _vm.notes.is_empty():
		_message.text += "\n[not built yet: %s]" % ", ".join(_vm.notes)
		_vm.notes = []
	_adopt_position_from_vm()
	if not _walk_path.is_empty() and _held_message == "":
		# Show the text once the walk arrives.
		_held_message = _message.text
		_message.text = ""
	if _vm.state == EclVM.State.NEW_ECL:
		if GameData.test_stops(_vm.new_ecl):
			# A test build's end (GameData.test_stops; main chat 263): a NEW_ECL out of the tested stretch (Silver
			# Blades: the Mines, the ice door, the Well's other gates) doesn't load; the script stops there and the
			# party stays where it stood, with the note in the text box.
			_vm.state = EclVM.State.DONE
			_vm.new_ecl = -1
			_message.text = String(GameData.game().get("test", {}).get("end", "THIS TEST BUILD ENDS HERE."))
	match _vm.state:
		EclVM.State.WAIT:
			if _vm.pic_pause:
				_pic_missing = true      # the PIC NOT FOUND pause: a key resumes the script (_unhandled_input)
				return
			if not _busy:
				_busy = true
				_hold_started = Time.get_ticks_msec()
				_timer.start(_script_delay())
			return
		EclVM.State.MENU:
			if _vm._menu_kind == "press":
				return   # drawn on row 24 by _show
			if _vm.menu_vertical:
				# The original clears the text area for a vertical menu and shows its question.
				_list_sel = 0
				EclVM.menu_hl = 0      # chat 122: a list opens with the shared highlight on its first word (0x2D6B9)
				if _held_message != "":
					_held_message = _vm.menu_question
				else:
					_message.text = _vm.menu_question
			var lines := PackedStringArray()
			for i in _vm.menu.size():
				lines.append(("%d) %s" % [i + 1, _vm.menu[i]]) if _vm.menu.size() > 1 else "Enter) %s" % _vm.menu[i])
			var options := "\n\n" + "    ".join(lines)
			if _held_message != "":
				_held_message += options
			else:
				_message.text += options
			return
		EclVM.State.SHOP:
			_place_left = []     # main chat 206 (DOSBox, 4.37's magic shop): the shop draws the place line anew
			_open_shop()
			return
		EclVM.State.TEMPLE:
			_place_left = []     # (Talonius' Curse charhlp.pas DisplayNoncombatInterface: shop and temple alike, read only)
			for m in _party:
				m.recalculate(_types)
			_sync_shell()
			_shop_look()
			_temple.note_runs = _vm.colour_runs_of(_vm.text)     # Pools' PRINT colours in the kept text (Combat 242)
			_temple.open(_party, _vm.selected, _vm.text)   # opens on the selected member (combat lane, Combat Chat 7); the script's text (Champions: Combat 186)
			_dev_reseed([_temple._rng])
			return
		EclVM.State.VAULT:
			_place_left = []
			_open_vault()
			return
		EclVM.State.COMBAT:
			_start_event_fight()
			return
		EclVM.State.PROGRAM:
			_run_program()
			return
		EclVM.State.INPUT:
			_typed.text = ""
			_typed.max_length = _vm.input_max
			_typed.placeholder_text = "a number, then Enter" if _vm.input_numeric else "type, then Enter"
			_typed.visible = true
			_typed.grab_focus()
			return
		EclVM.State.NEW_ECL:
			_end_look()
			if EclScript.rule("new_ecl_stops_picture_turn"):
				# Main chat 334 (Pools, *seen*: pdlab g333 ka3 / ka4 k25-k27, Kalistes' Parlor: ECL1.82 0x9B78 SPRITE_START
				# 255, 0, 44, then NEW_ECL 84's 'GIVE ME THE RING ...' at PRESS BUTTON: the original holds PIC 44's first
				# frame (the empty floor), and after NEW_ECL 82's same START and WAIT_KEY the creature rises; ours turned the
				# frames both times; Talonius' Pools eclmenu.pas EclInit, read only: a new block clears eclPicShown, the
				# PRESS prompt's animate flag): the picture on screen stays on its frame until one is drawn again.
				_pic_drawn = false
			# 0x6E12 names the data set (ECLn/GEOn...) the next block lives in.
			var set_no := _vm.read_byte(EclVM.FILE_SET)
			if _rest_script:
				# Q26 (a): the block is loaded, its arrival waits (see _deferred_arrival).
				_rest_script = false
				_enter_script(set_no if set_no >= 1 and set_no <= 8 else _vm_file, _vm.new_ecl, true, true, false, PackedByteArray(), true)
				_show()
				return
			_by_new_ecl = true
			if (_step_off_map or GameData.game().get("on_move_new_ecl_keeps_line", false)) and _pending_move >= 0 \
					and not _vm.on_overland and _vm.place_blank.is_empty():
				# chat 119: kept on the new area's square (see _place_left). Silver Blades (game.json
				# on_move_new_ecl_keeps_line, main chat 286): any step whose on-move leaves the block keeps it.
				_place_left_text = _place_line()
			elif _vm.box_line_kept != "":
				_place_left_text = _vm.box_line_kept  # main chat 206: Curse's CLEAR_BOX line (EclVM.box_line)
			_step_off_map = false
			_enter_script(set_no if set_no >= 1 and set_no <= 8 else _vm_file, _vm.new_ecl, true, true)
			return
		EclVM.State.ERROR:
			_message.text += "\n[script error: %s]" % _vm.error
	if _vm.state in [EclVM.State.DONE, EclVM.State.IDLE, EclVM.State.ERROR]:
		if _rest_script and _rest_clears:
			_vm.text = ""
			_vm.white_from = -1
			_message.text = ""
		if _rest_script and _walk_light_at_camp >= 0:
			# Pools (game.json menus walk_light_kept; Combat 288, *seen*: pdlab combat288 `V_rs` k05-k09, Vala's cave,
			# ENCAMP, REST: THE NOISE FROM THE DIGGING BREAKS YOUR CONCENTRATION ... (ECL1.37 0x8120), Enter: the walking
			# menu with ENCAMP lit, Enter camps again; ours lit MOVE; Talonius' Pools eclvm.pas GameLoop, read only: the
			# walking loop's choice put back after EnterCamp, whose interruption runs the area's entry 4): an interrupted
			# rest gives the walking light back when its script ends, as _on_camp_closed does after EXIT.
			EclVM.menu_hl = _walk_light_at_camp
			_walk_light_at_camp = -1
		_rest_redraw = false
		_rest_clears = false
		_rest_script = false
		if _deferred_then_arrive:
			# A LOOK with the arrival pending: the square's event, then the arrival (GAME.OVR 0x4156-0x4161),
			# the search flag still on (it goes back after both, 0x416D).
			_deferred_then_arrive = false
			if _deferred_arrival:
				_arrive_deferred()
				return
	_end_look()
	if _kov_from.x >= 0 and _vm.state == EclVM.State.DONE:
		_kov_moved()
		return
	if _pending_move >= 0 and _vm.state == EclVM.State.DONE and _deferred_arrival:
		# Q26 (a): a step with the arrival pending runs the loaded block's on-move, then the arrival,
		# and the party doesn't move (GAME.OVR 0x4199-0x41AC: no 0x49F0/1 write, no step).
		_pending_move = -1
		_arrive_deferred()
		return
	if _pending_move >= 0 and _vm.state == EclVM.State.DONE:
		# The step's on-move is done without leaving the area: the square of the attempt is
		# the previous square (GAME.OVR 0x41B9; see _try_move's note).
		# Chat 69 (check 121, 5:5's hedge): it is the square the party stands on once the on-move
		# is done (GAME.OVR 0x41B9 writes DS:0x6AAD/0x6AAE, the party's square): a script that
		# moved the party (CALL 0xC01E through the hedge) leaves the new square, not the attempt's.
		if _step_from.x >= 0 and not (_step_off_map and _vm.on_overland):
			var at := _step_from
			if not _vm.on_overland:
				at = Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
			_vm.write_byte(EclVM.PREVIOUS_X, at.x)
			_vm.write_byte(EclVM.PREVIOUS_Y, at.y)
		_finish_move(_pending_move)
	elif _arrival_pending and _vm.state == EclVM.State.DONE:
		# The arrival's init has ended after stopping for the player (see _enter_script).
		_arrival_pending = false
		if not _arrival_event(_arrival_after_init):
			_after_vm()
	elif _arrival_on_move and _vm.state == EclVM.State.DONE:
		# The arrival's on-move script is done (see _enter_script): a stop with the party moved
		# runs the new square's event, as at the end of a step.
		_arrival_on_move = false
		if _vm.read_byte(EclVM.MOVEMENT_BLOCK) == 255:
			_finish_move(int(_facing))
		else:
			# Otherwise the square's event follows, as after an on-move that doesn't stop
			# (GAME.OVR 0x400E: the arrival runs [0x49E5] whatever the on-move showed; chat 55,
			# DOSBox: 1:18's PLAZA AHEAD menu, DISGUISE, then 12,8's d25 and the goblins).
			_arrival_square_event()
			_after_vm()


## A LOOK's script has ended (or left the area): 0x6DCA goes back to SEARCH's bit (GAME.OVR 0x416D).
func _end_look() -> void:
	if _look_flag_after >= 0:
		_vm.write_byte(SEARCH_FLAG, _look_flag_after)
		_look_flag_after = -1
	if _look_light >= 0:
		EclVM.menu_hl = _look_light
		_look_light = -1


## The class tables read for every class `m` holds (Pools' aren't read yet: main chat 357).
static func _tables_cover(ct: ClassTables, m: PartyMember) -> bool:
	for c in m.class_indices():
		if c >= ct.thac0_60.size() or c >= ct.saves.size():
			return false
	return true


## NPC_ADD: the monster record joins the party as an NPC (the computer runs them in
## fights; control 128 + morale / 2). The original takes up to 8 in the party.
func _add_npcs() -> void:
	for req in _vm.npc_requests:
		if _party.size() >= 8:
			# Pools' original's bug (game.json npc_add full_marks_selected; docs/original-bugs.md PD1; Combat 262, seen at
			# ECL1.75's Shal): a full party joins no one, but the lit member takes the morale byte and plays as an NPC.
			if OriginalBugs.on() and bool(GameData.game().get("npc_add", {}).get("full_marks_selected", false)) \
					and _vm.selected >= 0 and _vm.selected < _party.size():
				var lit: PartyMember = _party[_vm.selected]
				lit.npc = 128 + int(req[1]) / 2
				lit.morale = lit.npc
				if lit.raw.size() > 0x84:
					lit.raw[0x84] = lit.npc
			continue
		var m := PartyMember.load_monster(_game_path, maxi(_vm_file, 1), int(req[0]))
		if m == null:
			continue
		m.is_monster = false
		var record_npc: int = m.raw[0x84] if m.raw.size() > 0x84 else m.npc   # Curse's game record 0xF7 (178 for ALIAS, DRAGONBAIT, AKABAR)
		m.npc = 128 + int(req[1]) / 2
		# ... written to the record's 0x84, the morale (ADD_NPC, GAME.OVR 0x38C4; chat 102, checks 54 and 367-372: ours
		# kept the monster record's, 255 for every NPC).
		m.morale = m.npc
		if m.raw.size() > 0x84:
			m.raw[0x84] = m.npc
		# ADD_NPC (GAME.OVR 0x38C4) sets the side byte 0x10E: 0 (with the party) for every NPC but
		# monster 0x18, which joins turned (1). The monster record's own 0x10E stayed before chat 29,
		# so with Combat Chat 6's turned members (0x10E = 1 fights with the monsters) DIRTEN fought
		# the party from his first fight (full run c29a, 2:15).
		# Curse's ADD_NPC (game.json npc_add.record_kept; main chat 197, check 725: ALIAS and DRAGONBAIT keep the
		# record's portrait, head 255) loads the record and draws nothing, sets no side (Talonius' Curse saveload.pas
		# AddCreatureToParty, read only): Pool's draws and side byte below are Pool's.
		var kept := bool(GameData.game().get("npc_add", {}).get("record_kept", false))
		if kept and m.raw.size() > 0xAB:
			# ... but its random id is the monster's id (AddCreatureToParty: randomId := id), the CPIC block its combat
			# icon is drawn from (combat_screen.gd _npc_pic): MON5CHA 59's AKABAR holds 255 there, the original's save
			# after his join 59 (check 1184's start, CHRDATG7 0x126). Ours kept 255 and drew a bare outline (P190).
			m.raw[0xAB] = int(req[0])
			# The game record's own random id (record.json "random id": Curse's 0x126; Silver's 0x12B, main chat 294,
			# DOSBox: SIR DERIC's join in ECL2.68 left 78 there, in memory and in the save).
			var rid_at := 0x126
			for f in RecordMap.fields():
				if String(f[0]) == "random id":
					rid_at = String(f[2]).hex_to_int()
			var grec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
			if grec.size() > rid_at:
				grec[rid_at] = int(req[0])
				m.set_meta(PartyMember.GAME_RECORD_META, grec)
		if m.raw.size() > 0x10F and not kept:
			m.raw[0x10E] = 1 if int(req[0]) == 0x18 else 0
			# ... and draws byte 0xAB and the portrait (main chat 101: GAME.OVR 0x1F248; MAD MAN traced,
			# GENHEERIS and PRINCESS FATIMA vary so in the original's saves). Monster 0x18 too (chat 102:
			# 4:10's mystic, LEVEL 6 MU, drawn 5, 2 under tpseed 11111111, check 367); DIRTEN's 0, 4 in the
			# saves is the shipped party's (slot J): he never joins by NPC_ADD.
			var rules := CreationRules.shared(_game_path)
			if rules.ok:
				var rng := RandomNumberGenerator.new()
				rng.randomize()
				rules.npc_join(m.raw, rng)
		# The join recounts the base skills from the levels (Talonius' Pool v1.3 AddCharToParty: RecalcBaseSkills):
		# base THAC0, saves, spell slots (main chat 164, check 370: PRINCESS FATIMA's monster record has base THAC0 42,
		# the original's save after her join 43, so her cached THAC0 44, ours' 43).
		# Curse (main chat 202, check 761, DOSBox: Hap's AKABAR BEL AKASH joined with base THAC0 40 and magic-user slots
		# 4 / 2 / 1; ours had Pool's recount, 39 and none): the join recounts with Curse's RecalcClassStats, and only when
		# the record's own NPC byte is over 127, before ADD_NPC writes the morale (Talonius' Curse saveload.pas
		# AddCharToParty, eclvm.pas EclAddNpc, read only).
		var ct := ClassTables.shared(_game_path)
		if CurseTraining.active():
			if ct != null and record_npc > 127:
				CurseTraining.recalc(m, ct, SpellTable.shared(_game_path), _game_path, _types)
		elif ct != null and m.raw.size() > 0xB8 and _tables_cover(ct, m):
			# Pools (main chat 357, Combat 277's request: Traned's NPC_ADD at the Descent, ECL1.35): its START.EXE gives ours
			# no class tables yet, so Pool's recount isn't run (it indexed past them: SCRIPT ERRORs); the record's own
			# values stand. Pools' own join recounts an NPC record over 0x7F (Talonius' Pools saveload.pas AddCharToParty:
			# RecalcClassStats, read only): not built (known-differences).
			m.apply_class_tables(ct, SpellTable.shared(_game_path))
		m.recalculate(_types)
		m.refresh_load_word()     # ADD_NPC works the record out again (0x3933; Combat Chat 29's load word)
		m.refresh_cache()         # ... its cached THAC0 and AC too (START.EXE 0xba:0xbb8; check 54: 41, not the record's 149)
		_party.append(m)
		# Death Knights (game.json npc_add lit_kept; Combat 220, DOSBox lab combat220 f/c4, d1: the High Clerist's Tower's
		# NPC_ADD 74, SIR DURFEY on row 10 in light cyan, SIR LOIN still lit after the script and after a turn): the
		# lit member stays. Before: the new member lit, Pool's rule.
		if not bool(GameData.game().get("npc_add", {}).get("lit_kept", false)):
			_vm.selected = _party.size() - 1
		_vm.list_lit = _vm.selected   # the join redraws the list
	_vm.npc_requests = []


## PROGRAM n from a script: 0 the party menu (training halls), 9 camp (the inns; the
## script ends there, as in the original), 8 the end of the game, 3 the party is lost.
func _run_program() -> void:
	# Silver Blades (main chat 252; game.json program_arms; Talonius' Silver Blades eclvm.pas EclProgram, read only): only
	# 0 and 9 do anything; another number (ECL1.3's demo PROGRAM 3) and the script goes on.
	var arms = GameData.game().get("program_arms", null)
	if arms is Array and not float(_vm.program) in arms:
		_vm.close_program()
		_after_vm()
		return
	match _vm.program:
		0:
			for m in _party:
				m.recalculate(_types)
			_party_menu.tables = ClassTables.shared(_game_path)
			_party_menu.spells = SpellTable.shared(_game_path)
			_party_menu.types = _types
			_party_menu.game_path = _game_path
			_sync_shell()
			# The hall opens on the selected member and leaves its own pick selected (Combat Chat 19, c18c7:
			# the original's training opened on BRAM, lit after the treasure, and DORN, trained last, paid at the inn).
			_party_menu._sel = clampi(_vm.selected, 0, maxi(_party.size() - 1, 0))
			# Curse (main chat 184): the game won (game.json "party_menu" "won_cell", 0x4CFD) refuses BEGIN.
			var won_cell := String(GameData.game().get("party_menu", {}).get("won_cell", ""))
			_party_menu.game_won = won_cell != "" and _vm.read_var(won_cell.hex_to_int()) != 0
			_party_menu.open(_party, _vm.read_byte(EclVM.TRAINING_MASK))
			# Main chat 194 (DOSBox, check 718: Ashabenford's HALL, BEGIN ADVENTURING: the village menu comes back with
			# INN lit, ours HALL): the hall's member list opens as a list, which puts the shared highlight on the first
			# word (Talonius' Curse menucore.pas MenuVertical, read only). Curse's rule; Pool's hall not looked at; Silver
			# Blades' MenuVertical keeps the light (menucore.pas, read only): not in its list.
			EclVM.menu_first("hall")
			_dev_reseed([_party_menu._rng])
		9:
			# Main chat 231 (DOSBox: camp at Dagger Falls' edge, EXIT: the edge's menu again; check 996, the town's
			# INN: its menu again; Talonius' Curse eclvm.pas GameLoop, read only: on the overland the walking menu
			# returns at once and the loop runs the block's entries 1 and 2): ours left the walking menu up.
			_camp_reruns = _curse_overland_block()
			_vm.close_program()
			_make_camp()
		3:
			# After THE ENTIRE PARTY IS KILLED!'s key the original quits to DOS (chat 122): ours goes to the start menu.
			_vm.close_program()
			_back_to_start()
		8:
			if CurseEnding.active():
				_curse_ending()
				return
			# Tyranthraxus is beaten: the closing pictures and words, then the script goes on.
			if _ending == null:
				_ending = EndingScreen.new()
				add_child(_ending)
				_ending.finished.connect(func() -> void:
					# The original redraws the 3D view after the closing scene: "KNOWING THAT
					# TYRANTHRAXUS..." shows over the hall, not the dragon's portrait (lab, chat 24).
					_event_image = null
					_vm.sprite_id = -1
					_vm.close_program()
					_after_vm()
					_show())
			_ending.open(_game_path)
		_:
			_vm.close_program()
			_after_vm()


## Curse's PROGRAM 8 (main chat 200; Talonius' Curse eclvm.pas EclProgram 8, read only): the ending's six screens
## (CurseEnding) over the screen as the fight left it, then every member healed to full and up again (OKAY, in play),
## the game marked won (game.json "party_menu" "won_cell": BEGIN refused from now on), the hall's mask set to every
## class and the session's no-fee training (CurseTraining.victory_start), and the hall's menu: the game ends there by
## EXIT TO DOS (the original's "You've won. Save before quitting?" comes only after a BEGIN, which the won game refuses).
func _curse_ending() -> void:
	if _ending != null and not _ending is CurseEnding:
		_ending.queue_free()
		_ending = null
	if _ending == null:
		_ending = CurseEnding.new()
		add_child(_ending)
		_ending.finished.connect(_after_curse_ending)
	var e := _ending as CurseEnding
	e.start_image = _screen.img.duplicate() if _screen != null and _screen.img != null else null
	e.typewriter = _vm.typewriter
	e.open(_game_path)


func _after_curse_ending() -> void:
	for m in _party:
		m.hp = m.hp_max
		m.status = PartyMember.STATUS_OKAY
		if m.raw.size() > 0x10D:
			m.raw[0x10D] = 1
	var won_cell := String(GameData.game().get("party_menu", {}).get("won_cell", ""))
	if won_cell != "":
		_vm.write_var(won_cell.hex_to_int(), 255)
	_vm.write_byte(EclVM.TRAINING_MASK, 0xFF)
	CurseTraining.victory_start = true
	_vm.program = 0
	_run_program()


## The hall's LOAD SAVED GAME (an empty party; main chat 103, DOSBox at 3:11, check 384): the slot loads straight into
## the adventure; a letter with no save leaves the hall open.
func _on_party_menu_load(letter: String) -> void:
	_starting_party = false
	_party_menu.visible = false
	if not load_original_save(letter):
		_party_menu.visible = true
		return
	_show()


func _on_party_menu_closed() -> void:
	for m in _party:
		m.recalculate(_types)
	if _starting_party:
		_starting_party = false
		# START MEMORIZED (QoL, SETTINGS): casters pick their spells first, memorized at once.
		# Not in the lab's bot or key-replay runs.
		var lab := Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--play=") or a.begins_with("--keys="))
		if CampScreen.start_memorized_on() and not lab \
				and _camp.open_start_memorize(_party, SpellTable.shared(_game_path)):
			return
		_begin_adventure()
		return
	_vm.write_byte(EclVM.TRAINING_MASK, 0)
	_message.text = ""
	if bool(GameData.game().get("party_menu", {}).get("begin_blanks_place", false)):
		# Curse's BEGIN draws the view's frame and the party, not the place line (Talonius' Curse chargen.pas MainMenu
		# 'B', read only): the hall's leaving text shows none; it comes back with the walking screen (main chat 200,
		# DOSBox, checks 752 and 753 at Tilverton's hall).
		_vm.place_blank = [_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15, _vm.read_byte(EclVM.PARTY_DIR) & 3]
		_vm.place_back_at_rest = true
	# The member lit in the hall stays the selected one (Combat Chat 19, c18c7 s3a -> slums2: DORN, trained
	# last, paid at the inn in the original; ours went back to ARN).
	if not _party.is_empty():
		_vm.selected = clampi(_party_menu._sel, 0, _party.size() - 1)
		_vm.list_lit = _vm.selected
		_vm.walk_selected = _vm.selected
	_vm.close_program()
	_after_vm()
	_show()


## LEVEL UP ANYWHERE (the Conveniences, main chat 201): back on the walking screen with nothing else up, a member whose
## experience reaches a level trains at once on the hall's screens (PartyMenu.open_level_up), free.
func _maybe_level_up() -> void:
	if not Conveniences.anywhere() or _mode != Mode.WALK or _busy or _battle_begins or _starting_party or _party.is_empty() \
			or not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR] or _shop.visible or _sheet.visible \
			or _combat.visible or _treasure.visible or _camp.visible or _temple.visible or _party_menu.visible \
			or (_start_menu != null and _start_menu.visible) or (_ending != null and _ending.visible) \
			or (_msg_screen != null and _msg_screen.visible) \
			or (_settings_screen != null and _settings_screen.visible) \
			or (_quest_screen != null and _quest_screen.visible):
		return
	var t := ClassTables.shared(_game_path)
	if not _party.any(func(m: PartyMember) -> bool: return Conveniences.ready(m, t)):
		return
	_party_menu.tables = t
	_party_menu.spells = SpellTable.shared(_game_path)
	_party_menu.types = _types
	_party_menu.game_path = _game_path
	_party_menu.open_level_up(_party)


func _on_level_up_done() -> void:
	for m in _party:
		m.recalculate(_types)
	_show()


func _begin_adventure() -> void:
	_new_game()
	_show()


## Opens the shop for the script's TREASURE item list.
## What a shop's or temple's screen shows as it opens (main chat 185). The original draws the portrait the script's
## last PICTURE set (Talonius' Pool and Curse charhlp.pas DisplayNoncombatInterface, SHOP_TEMPLE; read only): Curse's
## temples run PICTURE, the temple flag and COMBAT in one go (ECL2 block 1, 0x91D4), so ours' view had not been drawn
## since and the temple showed the old 3D view (DOSBox, Tilverton's Temple of Gond: the priest). Curse also prints the
## place line there (PrintPositionAndTime: "W 00:41 SEARCH"; game.json "shop_place_line"); Pool prints none.
func _shop_look() -> void:
	if _event_image != null:
		OverlayLook.last_view = _event_image
	OverlayLook.shop_place = ""
	if bool(GameData.game().get("shop_place_line", false)):
		OverlayLook.shop_place = _place_line() + (" SEARCH" if _searching else "")


func _open_shop() -> void:
	var list_id: int = _vm.treasure[_vm.treasure.size() - 1] if not _vm.treasure.is_empty() else 255
	# Death Knights' SHOP op made its stock already (list 254: ecl_vm.gd _shop_by_table; Combat 213).
	var stock: Array[GameItem] = _vm.treasure_items.duplicate() if list_id == 254 else _item_list(list_id)
	# As the original's shop lists them (lab, chat 10, New Phlan's arms shop): names built
	# from the name words, plural with the count ("4 DARTS", the record says "4 Dart"), and
	# a price of 0 shown as 1 ("10 ARROWS 1", "4 DARTS 1").
	var names := ItemNames.shared(_game_path)
	for it in stock:
		it.name = names.name_of(it)
		if it.price == 0:
			it.price = 1
	_sync_shell()
	_shop_look()
	# Curse's price scale cell (game.json shop.scale_cell; ShopScreen.price_scale); Pool has none.
	var scale_cell := String(GameData.game().get("shop", {}).get("scale_cell", ""))
	_shop.price_scale = _vm.read_byte(scale_cell.hex_to_int()) if scale_cell != "" else -1
	_shop.note_runs = _vm.colour_runs_of(_vm.text)     # Pools' PRINT colours in the kept text (Combat 239)
	_shop.open(stock, _party, "SHOP", _vm.selected, _vm.text)
	_dev_reseed([_shop._rng])


## A TREASURE item list: an ITEM<n>.DAX block (this area's file first), in reverse of
## stored order, as the original lists it. 255 = none.
func _item_list(list_id: int) -> Array[GameItem]:
	var items: Array[GameItem] = []
	if list_id == 255:
		return items
	var order := [_vm_file]
	for n in range(1, 9):
		if n != _vm_file:
			order.append(n)
	for n in order:
		var name := "ITEM%d.DAX" % n
		if not _dax_cache.has(name):
			_dax_cache[name] = DaxFile.open(_game_path.path_join(name))
		var dax: DaxFile = _dax_cache[name]
		if dax != null and dax.blocks.has(list_id):
			items = GameItem.list_from(dax.blocks[list_id])
			items.reverse()
			break
	var names := ItemNames.shared(_game_path)
	for it in items:
		if it.name == "":
			it.name = names.name_of(it)
	return items


## Encamp: the area's "on rest" script sets how often resting may be interrupted (zeroed on entering the area, not
## here: main chat 166).
## PROGRAM 9's camp on Curse's overland block: closing it runs the block's entries again (_on_camp_closed).
var _camp_reruns := false
var _pass_mem := []    # [memory, memory_hi, the VM's moves]: the overland memory a camp's pass started from (_on_camp_closed)


## Curse's overland script block (ECL1: its blocks are the overland's 80 / 81 and the title's demo 82; LOAD_AREA_MAP 127,
## 127, 127; the original's interface OVERLAND or a village's): its edges and towns are script menus, never the walking
## menu.
## Silver Blades' horizontal menus (game.json menus arrows_light; main chat 260): the arrows and 4 / 6 move the light.
func _menu_arrows_light() -> bool:
	return bool(GameData.game().get("menus", {}).get("arrows_light", false))


## Death Knights (game.json menus press_steps_cell; Combat 219): a script's PRESS and menus step the lit member only
## while that bank cell is 1 and the party isn't on the map of the lands (Talonius' Pools of Darkness eclmenu.pas
## MenuHorizontalCharacterSelect tests its zone's byte and the area map, read only). The cell is the map of the lands'
## flag (overland_walk's; the scripts' 0x4CF7, ours' 0x4AF7):
## ECL1.17 (the map of the lands) sets 1 at its init and 0 before every place's NEW_ECL (0x94A9), ECL1.16 sets 1 at the
## start, so a place entered from the map holds 0. DOSBox (:90, lab combat219): the outpost's A PLAIN HOME. after a LOAD
## of slot E (0x4CF7 1) stepped on Up, Up, Down (f/pc0-pc2); poked to 0 it held (pz0, pz1); back to 1 it stepped (p10,
## p11); Vingaard's sign (0x4CF7 0) held SIR LOIN on Up (f/w2), as Kalaman's PRESSes (Combat 215-218). No cell: always.
func _press_steps_here() -> bool:
	var cell := String(GameData.game().get("menus", {}).get("press_steps_cell", ""))
	if cell == "":
		return true
	return _vm.read_byte(cell.hex_to_int()) == 1 and not _kov()


func _curse_overland_block() -> bool:
	return CurseOverland.active() and _vm_file == 1 and _vm.ecl != null


var _walk_light_at_camp := -1


func _make_camp() -> void:
	if not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR]:
		_status.text = "Can't make camp in the middle of an event; finish it first."
		return
	if bool(GameData.game().get("menus", {}).get("walk_light_kept", false)):
		_walk_light_at_camp = EclVM.menu_hl
	if _vm.ecl != null:
		_sync_position_to_vm(_facing, true)
		_vm.clear_output()
		_vm.start(2)
	for m in _party:
		m.recalculate(_types)
		# Spells picked under MEMORIZE and not rested for are gone by the next camp, as after a load (chat 83,
		# DOSBox: ELWEN's MAGIC MISSILE picked, EXIT, ENCAMP, SAVE: not in her record; a save made before the
		# rest holds it as 0x80 + 15, loaded, ENCAMP: gone, REST TIME 00:00:00; check 221).
		# Death Knights keeps them (game.json spells_pending; Combat 212, DOSBox: BAND AIDA's CURE LIGHT WOUNDS spent at
		# ECL1.36's healing, ENCAMP, REST: REST TIME 00:04:15, lab combat212 o_c2.png; Talonius' Pools charhlp.pas
		# RemoveSpell, read only: a cast leaves its slot pending, the rest learns it again).
		if not bool(GameData.game().get("spells_pending", false)):
			m.cancel_learning()
	_camp.spells = SpellTable.shared(_game_path)
	_camp.place = _place_line()
	_camp.vm = _vm     # Silver Blades' ALTER LEVEL reads and writes the difficulty cell (Combat 156)
	# The camp opens on the member selected on the walking screen and hands its choice back
	# (one selection in the original; lab, chat 22: End x4, ENCAMP, MAGIC, SCRIBE answered for
	# DARKSTAR).
	_camp._sel = clampi(_vm.selected, 0, maxi(_party.size() - 1, 0))
	_sync_shell()
	_rider_step()     # chat 120: ENCAMP redraws the wilderness's view (DS:0x6DDC steps), as does its EXIT
	_camp.open(_party, _vm.read_byte(REST_PERIOD), _vm.read_byte(REST_PERCENT))
	_dev_reseed([_camp._rng, _camp._rng2])


func _on_temple_closed() -> void:
	_message.text = ""
	if not _party.is_empty():
		_vm.selected = clampi(_temple.who(), 0, _party.size() - 1)
		_vm.list_lit = _vm.selected
		_vm.selected_creature = -1
	_vm.close_temple()
	if not _closing_keeps_picture():
		_drop_event_picture()
	_after_vm()
	_show()


## Main chat 203 (DOSBox, Hap's temple of Sune: lab data/c203/ck157 a3, the 3D view after EXIT where the script
## stops with no redraw; Talonius' Curse and Pool eclvm.pas, the COMBAT op, read only): after a shop or temple, as
## after a fight, the original goes back to the walking screen and draws the 3D view, so the script's picture is gone.
## Taking it down sets _pic_drawn as PICTURE 255 would (Pool's scripts take it down right after: no change there).
## On Curse's overland the village picture stays (DisplayNoncombatInterface's OVERLAND case): not touched.
## Death Knights (game.json closing_keeps_picture_off_3d; Combat 231): with the 3D view off (the map of the lands) the shop
## and the temple leave the screen as it is on EXIT, so the script's picture stays (DOSBox lab combat231 f/p32, r42: the
## merchants' PIC 83 under THE MERCHANTS DISMANTLE THE WALLS., the pilgrims' 85 under THEY BLESS YOU AND MOVE ON., until
## ECL1.17's PICTURE 112; Talonius' Pools ShopMainMenu and EclCombat, read only: no redraw out of a dungeon). Ours dropped
## it and drew the last 3D square.
func _closing_keeps_picture() -> bool:
	return bool(GameData.game().get("closing_keeps_picture_off_3d", false)) \
			and (_vm.view_held if _vm.view_held >= 0 else _vm.mem[EclVM.VIEW_3D]) == 0


func _drop_event_picture() -> void:
	if _vm.on_overland:
		return
	if _event_image != null:
		_pic_drawn = true
	_event_image = null
	_vm.sprite_id = -1


## The walking menu's VIEW is open (the shop shares _sheet).
var _walk_view_open := false


## Leaving the walking menu's VIEW redraws the screen: the place line comes back even where a DAMAGE page
## blanked it (main chat 116, DOSBox 4:10's fumes: 1,13 S after EXIT; ours drew nothing until the next key).
## The picture or figure a stopped script left up goes too (DOSBox 2:20's rope booth after a wrong word: the 3D view
## after EXIT; SEARCH, Home/End, LOOK and a CAST with no spells keep it, ENCAMP drops it as here).
func _on_walk_view_closed() -> void:
	if not _walk_view_open:
		return
	_walk_view_open = false
	if _walk_light_at_camp >= 0:
		EclVM.menu_hl = _walk_light_at_camp
		_walk_light_at_camp = -1
	_event_image = null
	_vm.sprite_id = -1
	_vm.end_kept_blank()    # Pools: back from VIEW the view is drawn again after a CLEAR_BOX (Combat 277)
	_rider_step()     # chat 120: back from VIEW the wilderness's view is drawn again
	_show()


## A walking CAST whose member has no spells in memory (see the KEY_C branch).
var _cast_keeps_view := false


func _on_camp_closed() -> void:
	GameClock.add_minutes(_vm, _camp.minutes_passed)   # the camp has already run the effects
	# Death Knights (game.json menus.walk_light_kept; Combat 212, DOSBox: ENCAMP, REST, EXIT: ENCAMP lit again, lab
	# combat212 o_c4.png; ours lit SEARCH): the walking loop keeps its own light across the camp (Talonius' Pools
	# eclvm.pas GameLoop, read only: horizMenuChoice put back after EnterCamp).
	if _walk_light_at_camp >= 0:
		EclVM.menu_hl = _walk_light_at_camp
		_walk_light_at_camp = -1
	_vm.place_drawn = {}     # chat 121: leaving camp draws the screen anew (the time and sky as now)
	_vm.end_kept_blank()    # ... and the view after Pools' CLEAR_BOX (Combat 277)
	if not _party.is_empty():
		_vm.selected = clampi(_camp._sel, 0, _party.size() - 1)
		_vm.list_lit = _vm.selected
	# Leaving camp redraws the 3D view (P63, lab chat 29: the inn at New Phlan 6,12, PICTURE 24 then
	# PROGRAM 9; after EXIT the original shows the street at 6,13 N, not the innkeeper).
	if not _cast_keeps_view:
		_event_image = null
		_vm.sprite_id = -1
		# ... at the party's square now (Combat 219, DOSBox lab combat219 f/y3: the dream merchant's ADD 1 to C04B,
		# then PROGRAM 9; after EXIT the street at 9,14 W; ours kept 8,14's indoor view, _stale_view).
		_stale_view = []
	_cast_keeps_view = false
	# Leaving camp clears the text box (Talonius' Curse camp.pas CampMainMenu and Pool's camp.pas: ClearMessageWindow at
	# the end, read only; DOSBox, main chat 239, check 1179: Zhentil Keep's inn, YER ROOMS UPSTAIRS. then PROGRAM 9;
	# after EXIT the original's box is empty, ours showed the inn's line again).
	if _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		_vm.text = ""
		_vm.white_from = -1
		_message.text = ""
	_rider_step()
	if _camp_reruns and _vm.ecl != null and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		# Curse's overland block (area map 127): the original's loop runs entries 1 and 2 after the camp (see
		# _run_program's PROGRAM 9): the edge's or the town's menu comes back.
		_camp_reruns = false
		var mem_before := _vm.mem.duplicate()
		var hi_before := _vm.hi.duplicate()
		_vm.clear_output()
		_vm.start(0)
		_after_vm()
		if _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
			# The loop's pass writes the square before entry 2 (0x49F0/1, as a band step; Talonius' Curse eclvm.pas
			# GameLoop, read only; checks 1000, 1001: the Player's starts held 4 / 2 there, the original's save 3, its square).
			_vm.write_byte(EclVM.PREVIOUS_X, _vm.read_byte(EclVM.PARTY_X))
			_vm.write_byte(EclVM.PREVIOUS_Y, _vm.read_byte(EclVM.PARTY_Y))
			_vm.clear_output()
			_vm.start(1)
			_after_vm()
		# The original saves only in camp, before this pass (its CAMP's menu answer, 1.80's PATROL FOREST flag 0x4A13
		# still set); its load runs the init and the pass again. F2 at the menu the pass leaves saves that memory.
		_pass_mem = [mem_before, hi_before, _vm.moves]
	_camp_reruns = false
	if _arrival_pending and _vm.ecl != null and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		# Combat Chat 147: an arrival's init that ends in PROGRAM 9 goes on to the on-move and the square's event once the
		# camp closes (Talonius' Curse eclvm.pas EclProgram 9 then EclExit, NewEclDone's entries 1 and 2, read only;
		# DOSBox, lab rs147e keys #993-994: 4.35's init camps, EXIT, then the move entry's OYEZ). Ours stayed walking.
		_arrival_pending = false
		if not _arrival_event(_arrival_after_init):
			_after_vm()
		_show()
		return
	_show()


## Rest was interrupted: the area's "rest interrupted" script runs (usually an encounter).
func _on_rest_interrupted() -> void:
	GameClock.add_minutes(_vm, _camp.minutes_passed)
	_camp.minutes_passed = 0
	# A key typed during THE PARTY IS RUDELY INTERRUPTED! goes to the encounter's menu (Combat Chat 57, main chat 125).
	if _camp.typed_ahead != null:
		_type_ahead = null
		_type_ahead_add(_camp.typed_ahead)   # one key: its own kind (chat 127)
		_camp.typed_ahead = null
	if _vm.ecl != null:
		_vm.clear_output()
		_rest_script = true
		# Death Knights (game.json camp_rest interrupt_redraws; Combat 219, DOSBox lab combat219 f/u2-u5: the dream
		# merchant's PICTURE 93, PROGRAM 9, REST; the nightmare's lines over the 3D view at 9,14 W, and after JOURNAL
		# ENTRY 7's key and EXIT the box empty; Talonius' Pools eclvm.pas EnterCamp, read only: an interrupted rest
		# redraws the non-combat interface before entry 4 and the map view after it). Ours kept the merchant and the
		# journal's line.
		_rest_redraw = bool(GameData.game().get("camp_rest", {}).get("interrupt_redraws", false))
		# Pools keeps the box when the script ends (camp_rest interrupt_end_clears false; main chat 329, DOSBox lab
		# g329 rs7 k20-k21 and rs16 k18-k20: the heart's interrupted rest, ECL1.53 0x95CD, its fight won, then DUB!
		# stays on the walking screen; Talonius' Pools eclvm.pas EnterCamp, read only, redraws only the map view after
		# the script). Ours wiped it.
		_rest_clears = _rest_redraw and bool(GameData.game().get("camp_rest", {}).get("interrupt_end_clears", true))
		if _rest_redraw:
			_event_image = null
			_vm.sprite_id = -1
			# The view where the cells put the party (the merchant's ADD 1 to C04B before PROGRAM 9: 9,14, not 8,14).
			_pos = Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
			_facing = (_vm.read_byte(EclVM.PARTY_DIR) & 3) as DungeonView.Dir
			_synced = Vector3i(_pos.x, _pos.y, int(_facing))
			_stale_view = []
		_vm.start(3)
		_after_vm()
	_show()
	_type_ahead_go()


## Open squares ahead of the party (0..2), as the encounter menu measures distance.
func _open_ahead() -> int:
	# GAME.OVR 0x7955 (combat lane, Combat Chat 30): with ECL 0x49E6 at 0 (the bands' scripts clear it
	# while the wilderness view is up) it is 2, without looking at a map.
	if _vm.read_var(0x49E6) == 0:
		return 2
	# Main chat 238 (DOSBox, check 1153: ECL2.3 0xA2F1 turns the party south (C04D 2), CALL 0x2E10, then SPRITE_START 1,
	# 2, 1: the original draws the Fire Knife small down the southern corridor; ours measured from the square the party
	# had walked in facing (west, a wall) and drew the picture). The original's script cells are the party's place
	# (Talonius' Curse eclmenu.pas: a write sets partyPos at once; eclvm.pas EclSetupMonster measures MaxMonsterDist
	# from partyPos; read only), so the distance is measured from them.
	var map: GeoMap = _maps[_map_index].map
	# Combat 273 (DOSBox lab combat273 c273arr2: the Aerie's arrival from the overland, ECL1.33 0x8066 SPRITE_START 27,
	# 1, 255, 1 in the init after LOAD_FILES 33: the dragons one square north, 22,7 ...; Talonius' Pools eclvm.pas
	# EclLoadFiles loads the map at once, read only): an init's LOAD_FILES map is measured, though the walking screen
	# changes to it only after the init (ours measured the last area's map: distance 0, the dragons beside the party).
	if not _vm.on_overland and not _vm.area_map.is_empty() and int(_vm.area_map[0]) < 127 \
			and _maps[_map_index].id != int(_vm.area_map[0]):
		for m in _maps:
			if m.id == int(_vm.area_map[0]):
				map = m.map
				break
	var x := _vm.read_byte(EclVM.PARTY_X)
	var y := _vm.read_byte(EclVM.PARTY_Y)
	var f := _vm.read_byte(EclVM.PARTY_DIR) & 3
	if x >= GeoMap.SIZE or y >= GeoMap.SIZE:
		x = _pos.x
		y = _pos.y
		f = int(_facing)
	var field := Battlefield.build(map, x, y)
	return Placement.encounter_distance(field, x, y, f, 2)


## Game time passes outside camp and combat: the clock moves and everyone's spell effects
## run down with it.
func _pass_time(slot: int, amount: int) -> void:
	var minutes := GameClock.advance(_vm, slot, amount)
	_show_time_news(SpellCaster.pass_time(_party, minutes))


## Lines from effects that ran their course as time passed ("ROTS...").
func _show_time_news(news: PackedStringArray) -> void:
	if not news.is_empty():
		_message.text = "\n".join(news)


## The loaded monsters' sides for the fight (game.json "monster_side_from_record"; Champions, main chat 272): a
## monster whose own record says it is not hostile (the engine's 0x10E, Champions' 0x18A) fights on the party's side,
## computer-run (0x80, as a script's). DOSBox: Jelek's ambush (ECL2 block 50 0x978B, LOAD_MON 54 MYSELLIA, "A SMALL
## FIGURE JOINS THE BATTLE ON YOUR SIDE."): her record's byte is 0, the others' 1; ours had her attack SIR LOIN in the
## first round. Talonius' Silver Blades and Curse (read only) leave a loaded monster's side to its record too. The
## block is read as it stands (PartyMember.load_monster would draw the icon colours' dice again). The VM's own list
## (what a script reads at 0x10C) is left as it was.
func _record_teams() -> Array[int]:
	var teams: Array[int] = _vm.monster_teams.duplicate()
	if not GameData.game().get("monster_side_from_record", false):
		return teams
	var file_no := int(GameData.game().get("monster_file", 0))
	if file_no <= 0:
		file_no = maxi(_vm_file, 1)
	var cha := DaxFile.open(_game_path.path_join("MON%dCHA.DAX" % file_no))
	if cha == null:
		return teams
	var k := 0
	for row in _vm.monsters:
		var block: PackedByteArray = cha.blocks.get(int(row[0]), PackedByteArray())
		if RecordMap.active() and block.size() >= RecordMap.game_size():
			block = RecordMap.to_engine(block)
		var friendly := block.size() > 0x10E and block[0x10E] == 0
		for i in int(row[1]):
			if k < teams.size() and friendly and teams[k] == 0:
				teams[k] = 0x80
			k += 1
	return teams


## Runs the fight an event script asked for, then lets the script carry on. A COMBAT with
## treasure but no monsters is a treasure find: straight to the treasure.
func _start_event_fight() -> void:
	_init_line_facing = []    # the fight's end redraws the place line (see _init_line_facing)
	_fight_treasure = _vm.treasure.duplicate()
	_fight_made = _vm.treasure_items.duplicate()
	# CALL 0x8000 (the arena): the opponent is a copy of the duelist, as GAME.OVR builds it
	# (overlay at file 0x74D3, routine +0x1A6F): the whole record and its items copied,
	# named ROLF, no money, morale 0xB2, drawn as combat picture 11. Lab 2026-11-11: ROLF
	# shows the duelist's HP, AC and weapon (14, 1, FLAIL for Thrender Grone).
	var opponents: Array[PartyMember] = []
	_arena = false
	if _vm.duel == 1 and _vm.selected >= 0 and _vm.selected < _party.size():
		_arena = true
		var copy := _party[_vm.selected].clone()
		copy.name = "ROLF"
		copy.is_monster = true
		copy.set_meta("arena_double", true)
		for k in copy.money.size():
			copy.money[k] = 0
		if copy.raw.size() > 0x84:
			copy.raw[0x84] = 0xB2
			copy.morale = 0xB2
		copy.recalculate(_types)
		opponents.append(copy)
	if _vm.monsters.is_empty() and opponents.is_empty():
		Combat.after_fight_removals(_party)   # Curse: PostCombat's effect removals run here too (combat lane, Combat Chat 137)
		_after_fight([], "THE PARTY HAS FOUND TREASURE!")
		return
	for m in _party:
		m.recalculate(_types)
	var map: GeoMap = _maps[_map_index].map
	if _no_map and GameData.game().get("placement_map_walls", false):
		# Main chat 244 (Combat Chat 145's request; DOSBox cen145a, check 1007's start: the centaurs at 7,15 E on the
		# overland, 13-18 at 10,15, east of their square): after an overland load the original's map buffer is empty,
		# and the placement's walls read it (Talonius' Curse WallBetween, GetBarrierType, read only: no wall, side open);
		# ours read the map last decoded and refused the ring east. An empty map: every side on the map open.
		var empty := PackedByteArray()
		empty.resize(GeoMap.BLOCK_SIZE)
		map = GeoMap.decode(empty)
	# CALL 0x8000 / 0x8001: a duel; only the member WHO picked fights.
	var fighters: Array[PartyMember] = _party
	_duelist = null
	if _vm.duel != 0 and _vm.selected >= 0 and _vm.selected < _party.size():
		_duelist = _party[_vm.selected]
		fighters = [_duelist]
	_vm.duel = 0
	# A fight's setup refreshes each fighter's cached THAC0 and AC (GAME.OVR 0xD8DA, START.EXE 0xba:0xbb8;
	# main chat 82): a TRAIN's stale cache lasts until then (an encounter whose monsters flee doesn't refresh: p36h1 at 1:18).
	for m in fighters:
		m.refresh_cache()
	if dev_rng != null:
		CombatScreen.dev_seed = dev_rng.randi() | 1
	# The script's fight modifiers (ECL 0x6E70-0x6E72: the kobold caves' nets; side lane).
	_combat.area_mods = [_vm.read_byte(0x6E70), _vm.read_byte(0x6E71), _vm.read_byte(0x6E72)]
	_combat.anti_magic = _vm.read_byte(0x49E5) > 0   # the shell (combat lane, Combat Chat 2)
	_combat.area_block = _vm.read_byte(CURRENT_BLOCK)   # the clutter rule (combat lane, Combat Chat 5)
	_combat.wall_set = _vm.wall_set   # Pools' dungeon field by wall set (combat lane, Combat Chat 240)
	# The wilderness field (combat lane, Combat Chat 30): in the bands' blocks (the view DS:0x49FA
	# 2-4) the band, the party's band square (ECL 0x49C3 / 0x49C4) and ECL 0x4AB3.
	_combat.wild = [_vm_block - 25, _vm.read_var(0x49C3), _vm.read_var(0x49C4), _vm.read_var(0x4AB3)] \
			if _vm_block in _wild_blocks() else []
	_combat.open_two = _vm.read_var(0x49E6) == 0   # COMBAT's distance is 2 (GAME.OVR 0x253D, 0x7955)
	_combat.hostile_dirs = _vm.hostile_dirs   # Death Knights: SPRITE_START's ways for the foes (Combat 225)
	_combat.wild_river = _vm.read_var(PoolsWild.river_cell()) != 0   # the wilderness field's river (combat lane, Combat Chats 211, 256)
	# Curse's overland field (main chat 192): a fight while the cell 0x4BE6 is 0, by the place number.
	_combat.curse_wild = _vm.read_byte(EclScript.to_engine(CurseOverland.location_cell())) if CurseWild.active() and CurseOverland.active() \
			and _vm.read_var(0x49E6) == 0 else -1
	if _duelist != null:
		_combat.duel_party = _party.duplicate()   # a duel's figure order (combat lane, Combat Chat 6)
	if CombatScreen.paced():
		# Combat's: the original's fight setup prints "A battle begins..." on row 24 (light green)
		# before the battlefield shows (GAME.OVR 0xE448; ~0.2 s in main's cold-open capture).
		# Chat 125 (GAME.OVR 0xE435, DOSBox at speed 4, check 84's start: COMBAT at the goblins' menu): first a DELAY
		# (game speed x 225 ms, 0x709:0xDBE: 0.83 s, row 24 blank), then the text; a key typed meanwhile reaches no
		# menu (Q typed 0.5 s after COMBAT: the fight's first menu still waited). Ours showed the text at once and
		# its first menu took a key typed 0.2 s on. Keys typed during the DELAY are dropped (_unhandled_input).
		# Chat 126: the fight's setup doesn't flush the keys: it drops one after each of its three steps and one per
		# combatant placed (GAME.OVR 0xE4B2 / 0xE4BB / 0xE4C4 and 0xE1EC: START.EXE 0x899:0x122, read a key if one
		# is waiting), all within the text's first moment; a key typed later in the text stays for the first menu
		# (DOSBox at speed 4, check 84's goblins: Q typed 0.02 s after the text appeared reached no menu, Q at
		# 0.07-0.15 s ran the fight on QUICK). Ours dropped every key through the text.
		_battle_begins = true
		_battle_wait = true
		_battle_keys.clear()
		_show()
		await SafeWait.secs(self, maxf(CampScreen.speed * 0.225, 0.001))
		_battle_wait = false
		_show()
		await SafeWait.secs(self, 0.05)
		_battle_keep = true
		await SafeWait.secs(self, 0.15)
		_battle_keep = false
		_battle_begins = false
	# The fight's setup works out every record in its list, the members who are down too (Talonius' Pool v1.3
	# InitCreatureCombatData: RecalcStats for each; main chat 165, check 69: DIRTEN, down before 5:6's fight, kept a made
	# start's 0 load in ours, the original's 29399). Combat's own setup does it for the figures it places.
	for m in _party:
		(m as PartyMember).refresh_load_word()
	# Pools: the distance left in bank 0, whatever the session did (EclVM.approach_in_bank; Combat 243).
	# Champions (game.json approach_kept; Combat 286, *seen*: klab combat281 `a4l`, Throtl's ZOMBIES AND RATS at 1,13 S,
	# LEAVE: THE RATS CATCH YOU! after the script puts the party back on 1,12; the ten rats beside the party, 27,13 on;
	# ours, measuring again from 1,12, one square off, 32,18 on): the distance is SPRITE_START's, measured where it ran,
	# less each ADVANCE (the approach cell), and COMBAT only lowers it by the squares open ahead now (Talonius' Silver
	# eclvm.pas EclSetupMonster and the COMBAT step, read only).
	var kept := EclVM.approach_in_bank() or bool(GameData.game().get("approach_kept", false))
	var far_max: int = _vm.read_byte(EclVM.approach_at()) if kept else _vm.encounter_max
	var far_adv: int = 0 if kept else _vm.encounter_advances
	_combat.open_event(_game_path, map, _pos.x, _pos.y, int(_facing), fighters, maxi(_vm_file, 1),
		_vm.monsters, far_max, far_adv,
		_vm.read_byte(EclVM.MORALE_BASE), _vm.read_byte(EclVM.AMBUSH), opponents, _record_teams(), _vm.monster_morale)
	_log_fight_lines()
	if not _battle_keys.is_empty():
		# The fight takes them one at a time, and each computer-run turn's opening drops one (main chat 127's request
		# 2: Combat's CombatScreen.queue_keys / Combat.key_queue).
		_combat.queue_keys(_battle_keys.duplicate())
		_battle_keys.clear()
	# The original clears the surprise flag after every round's initiative (GAME.OVR 0x98F4: game
	# state +0x596 = 0), so it counts for this fight's first round only and a later fight without
	# its own SURPRISE starts even (Combat Chat 16, Player 11's p11t1 draw 3613; combat lane).
	_vm.write_byte(EclVM.AMBUSH, 0)


## Death Knights keeps a member's spells in its own file (game.json spells_file; combat lane, Combat Chat 211): <stem>.WIZ,
## 220 bytes: the memorized spell ids (0x80 on one still to be memorized) in the first 73 bytes, a byte per spell id
## from 0x49 set when the spell is known, then the casters' slot counts (four classes x 8 levels from 0xBC; not read
## yet). Read from the Coach's B: BAND AIDA's 1 3 3 3 3 23 23 25 41 41 41 58 58 58 104 106, MOONSHINE's 15 21 21 34
## 34 34, each flagged known; DKK's spell table names them BLESS, CURE LIGHT WOUNDS ... MAGIC MISSILE, SLEEP, STINKING
## CLOUD. A member without the file (a fighter) has none.
func _load_spells_file(m: PartyMember, stem: String) -> void:
	var sf: Dictionary = GameData.game().get("spells_file", {})
	if sf.is_empty():
		return
	var path := GameData.real_path(stem + "." + String(sf.get("ext", "WIZ")))
	if not FileAccess.file_exists(path):
		return
	var w := FileAccess.get_file_as_bytes(path)
	var out: Array[int] = []
	for i in range(mini(int(sf.get("memorized", 73)), w.size()) - 1, -1, -1):
		if w[i] != 0:
			out.append((w[i] & 0x7F) + PartyMember.LEARNING if w[i] & 0x80 else w[i])
	m.memorized = out
	var known := String(sf.get("known_at", "0x49")).hex_to_int()
	var count := int(sf.get("known", 115))
	if m.spell_book.size() < count:
		m.spell_book.resize(count)
	for id in range(1, count):
		if known + id < w.size():
			m.spell_book[id - 1] = 1 if w[known + id] != 0 else 0
	m.set_meta("spells_file", w)


## P58: the fight's lines (Combat.message, each blow and spell line as shown; GUARD's muted lines left out) go to the
## message log.
func _log_fight_lines() -> void:
	var c = _combat.get("_combat")
	if c == null or not (c as Object).has_signal("message"):
		return
	c.message.connect(func(t: String) -> void:
		if not bool(_combat.get("_muted")):
			_msg_log.fight_line(t + _log_cast_name(t)))
	if (c as Object).has_signal("log_note"):
		# P202: lines for the log only, never shown on the fight's screen (a save made or failed: Combat's to emit).
		c.log_note.connect(func(t: String) -> void: _msg_log.fight_line(t))


## P202: a player's announced cast (CASTS A SPELL / USES AN ITEM before the aim; no SPELL: line follows it) carries the
## spell's name in the log ("... CASTS A SPELL: SLEEP"); a computer's cast gets it from its SPELL: line (MessageLog).
func _log_cast_name(t: String) -> String:
	if not (t.ends_with(" CASTS A SPELL") or t.ends_with(" USES AN ITEM")) or not bool(_combat.get("_announcing")):
		return ""
	var c = _combat.get("_combat")
	var magic = c.get("magic") if c != null else null
	if magic == null:
		return ""
	var n := String(magic.table.name_of(int(_combat.get("_spell_id"))))
	return ": " + n if n != "" else ""


## P58: the area, day number and minute of the day for a new message log line.
func _log_where() -> Array:
	var area := ""
	if not _maps.is_empty():
		area = _area_name(_maps[_map_index]).to_upper()
	var day := _vm.read_var(GameClock.BASE + 6) * 360 + _vm.read_byte(GameClock.BASE + 5) * 30 \
		+ _vm.read_byte(GameClock.BASE + 4) + 1
	return [area, day, GameClock.hour(_vm) * 60 + GameClock.minute(_vm)]


## P58: H and Esc open the message log in play; not in a lab run or a replay (--keys=, --play=: the checks, the match
## and RECORD MY GAME's replays keep their frames; GBR_LOG_KEYS=1 lets a lab run open it), nor with Ctrl / Alt / Shift.
func _msg_log_keys(ev: InputEventKey) -> bool:
	if ev == null or ev.ctrl_pressed or ev.alt_pressed or ev.shift_pressed or ev.echo:
		return false
	if OS.get_environment("GBR_LOG_KEYS") == "1":
		return true
	if OriginalBugs.lab_run():
		return false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--keys=") or a.begins_with("--play="):
			return false
	return true


var _duelist: PartyMember = null
var _arena := false
var _fled := false   # the party ran from the fight: the treasure menu's EXIT ends it with 0x6DC7 = 129
var _mirror_lost := false   # Curse: lost with ECL 0x6DE6 set (the party stands up): EXIT ends it with 0x6DC7 = 0x80
var _look_light := -1     # Pools (game.json menus look_keeps_light): the walking light when a LOOK began
var _look_flag_after := -1     # a LOOK's script is running: 0x6DCA's value for when it ends
## Q26 (Jeremy, (a)): a NEW_ECL from the rest-interrupted script loads the block and stops; the arrival
## (init, on-move, event) waits for the next step or LOOK (GAME.OVR 0x3B19 returns without testing 0x442F).
var _rest_script := false        # the running script started from an interrupted rest
var _rest_redraw := false        # ... and it drops the picture first (camp_rest interrupt_redraws)
var _rest_clears := false        # ... and its end clears the box (interrupt_redraws, unless interrupt_end_clears is false)
var _deferred_arrival := false   # 0x442F still set: the loaded block's arrival hasn't run
var _deferred_prev_block := -1   # the block left (its menu mode is 0x49F9's at the arrival)
var _deferred_then_arrive := false   # a LOOK's event is running: the arrival follows it
var _battle_begins := false    # row 24 says A BATTLE BEGINS... for a moment before a fight (Combat)
var _battle_wait := false      # ... after the DELAY before it (row 24 blank; chat 125)
var _battle_keep := false      # the text's later part: a key typed now is kept for the first menu (chat 126)
var _battle_keys: Array = []      # the keys typed then, in order
var _ending: EndingScreen


## Hirelings take their cut of the coins before the party sees them, as the original does
## (GAME.OVR, before the treasure screen): every conscious member whose record byte 0x84
## has bit 7 set (a hired NPC) counts (0x85 & 7) shares, everyone else one; from each kind
## of coin each hireling's shares of (pool / total shares) leave with them. Returns the
## original's lines ("<NAME> TAKES AND HIDES HIS SHARE."), shown on a page of their own (main chat 104).
func _hirelings_take_shares(spoils: Spoils) -> PackedStringArray:
	var shares := 0
	var total := 0
	var who := PackedStringArray()
	for m in _party:
		var r: PackedByteArray = m.raw
		if r.size() > 0x85 and r[0x84] > 0x7F and m.status == 0:
			shares += r[0x85] & 7
			total += r[0x85] & 7
			if r[0x85] > 0:
				who.append(("%s takes and hides his share." % m.name).to_upper())
		else:
			total += 1
	if shares == 0 or total == 0:
		return PackedStringArray()
	var took := false
	for k in spoils.money.size():
		if spoils.money[k] > 0:
			# Chat 104 (DOSBox, checks 393-394): the original keeps a share's size in a byte (GAME.OVR 0x6928
			# `mov [bp-7],al` after the long division): 3000 gold over 8 shares is 375, so a hireling with 3
			# shares takes 119 x 3 = 357, not 1125 (bug 21; whole with ORIGINAL'S BUGS off).
			var per: int = spoils.money[k] / total
			if OriginalBugs.on():
				per &= 0xFF
			spoils.money[k] -= per * shares
			took = true
	return who if took else PackedStringArray()


func _on_event_fight_finished(result: int) -> void:
	if result == 2:
		_msg_log.fight_line("THE PARTY HAS FALLEN.")     # P58
	GameClock.add_minutes(_vm, _combat.rounds())   # a minute a round; effects ran in the fight
	if _duelist != null:
		# The members set aside for a duel age their effects by the fight's rounds too (chat 66, check 95:
		# 1:18's buccaneer duel, a 2-minute effect 1 on all six; the original's save has it gone from the
		# five who stood aside as from the duelist; the original's figure list holds them, ours' fight ticks
		# only its fighters).
		var aside: Array = []
		for m in _party:
			if m != _duelist:
				aside.append(m)
		_show_time_news(SpellCaster.pass_time(aside, _combat.rounds()))
	else:
		# So do the members left out of the fight (down before it: not fielded): the round's clock (0xA093 ->
		# 0x241A1) ages the whole party's effects (chat 149, DOSBox, check 581: Player 11's p11t1 ogres with
		# CEDRIC dead from before: his effect 8 went 62680 -> 62674 over the 6 rounds; ours kept 62680).
		var fielded := {}
		for c in _combat._combatants:
			if not c.get("aside_body", false):     # (a body aimed at stays an aside member: Combat.claim_aside_body)
				fielded[c.who] = true
		var out: Array = []
		for m in _party:
			if not fielded.has(m):
				out.append(m)
		# A minute a round (0xA093 pushes 1 minute, as the fighters' tick): an effect that ends and renews inside the
		# fight (a slowed poison's 10-minute tick) renews from the round it ended in (chat 150, DOSBox, check 582:
		# CEDRIC unconscious from before the ogres, his tick due in 2 minutes; the one lump of rounds renewed it late).
		if not out.is_empty():
			var news := PackedStringArray()
			for r in _combat.rounds():
				news.append_array(SpellCaster.pass_time(out, 1))
			_show_time_news(news)
	# The fight's end turns every dying member of the party unconscious, a member down before the fight
	# too (the original's figure list holds the whole party; Combat's finish() covers the fighters).
	# Chat 61: since a script's DAMAGE leaves a member dying, check 69's DIRTEN (the priest's fireball
	# before the fight) is 4 in the original's save after the fight.
	# Combat Chat 46 (Jeremy's P89; GAME.OVR 0x5C08): an unconscious member with hit points stands up OKAY, unless the
	# party ran away (DOSBox: RHIANNON unconscious at 5 HP from before the Slums' orcs, OKAY after them).
	for m in _party:
		if (m as PartyMember).status == PartyMember.STATUS_DYING:
			(m as PartyMember).status = PartyMember.STATUS_UNCONSCIOUS
		elif result != 3 and (m as PartyMember).status == PartyMember.STATUS_UNCONSCIOUS and (m as PartyMember).hp > 0:
			(m as PartyMember).status = PartyMember.STATUS_OKAY
	# Curse (game.json mirror_stands_up; Talonius' Curse postcbt.pas DetermineCombatResults, read only; Combat Chat 117):
	# with ECL 0x6DE6 (Curse's 0x7EE6) set, a fight not fled stands every dying member, and every unconscious one with
	# no hit points, up OKAY at 1 HP (Pool's only keeps the party from being destroyed). Hap's lava tube sets it (5:50
	# 0x9A07): DOSBox, check 794, ALWYN and DURGIN bandaged at 0 HP were OKAY at 1 HP in the original's save.
	var mirror_up: bool = result != 3 and _vm.read_byte(0x6DE6) != 0 and bool(GameData.game().get("mirror_stands_up", false))
	if mirror_up:
		for m in _party:
			var pm := m as PartyMember
			if pm.status == PartyMember.STATUS_UNCONSCIOUS:
				pm.status = PartyMember.STATUS_OKAY
				if pm.hp <= 0:
					pm.hp = 1
				if pm.raw.size() > 0x10D:
					pm.raw[0x10D] = 1
	# The fight drew over the view: back on the walking screen the original shows the 3D view, not
	# the encounter's picture (chat 40, DOSBox: the Slums' orcs at 13,1 W, the corridor after the
	# treasure; the picture stays up only until the fight opens).
	_event_image = null
	_vm.sprite_id = -1
	# ECL 0x6DC8: how many monsters the fight put down (GAME.OVR 0x672A counts the combatants it
	# takes off the list). Lab, chat 18: 4:10's army of 105 skeletons, 63 on the field (the most a
	# fight holds), all destroyed: after the script's SUBTRACT [6DC8], [4A01] and ADD [6DC8], [4A39]
	# the original's save had 0x4A01 = 42 and 0x4A39 = 63. Ours had left it 0, so the graveyard's
	# kill counters (and 2:20's, 8:16's) never grew.
	# Chat 72: the original counts every monster figure it takes off the list that is out of the fight
	# (record +0x10D not 1), so one that got away off the field counts too (p25e4: 8:16's lizard men, 20
	# and 4 giant lizards, two of them got away: 0x6DC8 24, then 0x4A5D 20 and 0x4A5F 4 in the original's
	# save; ours counted 22). Spoils still go by defeated() (no experience for those that got away).
	var off := _combat.defeated().size()
	for c in _combat._combatants:
		if c.team == 1 and c.get("fled", false) and c.has("away_round"):
			off += 1
	_vm.write_byte(EclVM.DEFEATED, mini(off, 255))
	if result == 2 and _duelist != null:
		# A lost duel isn't a lost fight (chat 64, DOSBox, 1:18's buccaneer, CALL 0x8001, check 96): the
		# members set aside are still standing, so the fight ends as any other: "YOU HAVE LOST THE DUEL.
		# THE DUELIST RECEIVES 0 EXPERIENCE POINTS.", the treasure menu (VIEW POOL EXIT), then the script
		# with 0x6DC7 = 0 (THE BATTLE IS OVER, THE PATRONS RETURN TO DRINKING.). Ours went on with 129
		# (THE BUCCANEER SMILES ...). The arena's (0x8000) lost duel is taken to be the same (not seen).
		_arena = false
		_fight_treasure = []
		_after_fight([], "YOU HAVE LOST THE DUEL.\n\nTHE DUELIST RECEIVES 0\n\nEXPERIENCE POINTS.")
		return
	if result == 3:
		# The party ran: the results page and the treasure menu, as after a win, then the script goes on
		# with 0x6DC7 = 129. Chat 112 (DOSBox, 4:2's courtyard fled south, twice): THE PARTY HAS FLED. /
		# EACH CHARACTER RECEIVES 0 EXPERIENCE POINTS. (PRESS <ENTER>/<RETURN> TO CONTINUE), then VIEW POOL
		# EXIT with nothing to take (a splint mail dropped on the field wasn't in it), then YOU ARE CHASED OUT
		# INTO THE STREETS. Ours went straight to the script. A flee after kills: assumed the same (not seen).
		_fight_treasure = []
		_fight_made = []
		_fled = true
		if bool(GameData.game().get("fled_removes_fallen", false)):
			# Curse (Combat Chat 144, game.json fled_removes_fallen; Talonius' Curse postcbt.pas DetermineCombatResults, read
			# only): a party that fled keeps the members who ran and removes the rest, the fallen on the field and those
			# down before the fight. DOSBox fl144b (Mogion's altar, the members walking off the field): ALWYN, NESSA,
			# ALIAS and DRAGONBAIT left down; the fight again after THE MONSTERS CATCH YOU had TOMAS, GARRET, DURGIN and
			# FAELAR only (the Player's log line 1535, and 16 who-acts-next d100s at draws 7869-7884, not 20).
			var ran := {}
			for c in _combat._combatants:
				if c.team == 0 and c.get("fled", false):
					ran[c.who] = true
				elif c.get("charm_fled", false):
					# Champions (Combat 267, combat.gd charmed_members_up): a charmed member still up counts as one who
					# ran, and comes back uncharmed (DOSBox c2p1: AXEL GREASE alone, STATUS: OKAY, no effects).
					ran[c.who] = true
					SpellCaster.remove_effect(c.who, CombatSpells.EFFECT_CHARM)
			for m in _party.duplicate():
				if not ran.has(m):
					_party.erase(m)
					_vm.party_changed = true
			_vm.selected = clampi(_vm.selected, 0, maxi(_party.size() - 1, 0))
			_vm.list_lit = _vm.selected
		_after_fight([], "THE PARTY HAS FLED.")
		return
	# GAME.OVR 0x5A47: with ECL 0x6DE6 = 1 (only New Phlan's tavern brawl, 3:0 0xA76D) every player
	# character counts as standing (0x5B0F), so the party is never destroyed: the fight ends as won
	# (0x6DC7 = 0, no experience if nobody is up, the pile) and the script goes on (THE CITY WATCH
	# CHARGES IN). Chat 63; ours ended the game.
	# Curse: with the flag set the party is lost only when nobody is even down but alive (DetermineCombatResults'
	# anyAlive): the members stood up above count.
	if result == 2 and _vm.read_byte(0x6DE6) != 1 \
			and not (mirror_up and _party.any(func(m): return (m as PartyMember).status == PartyMember.STATUS_OKAY)):
		_party_lost()
		return
	if result == 2 and mirror_up:
		# Curse's summary with the flag and nobody standing at the end (PostCombatSummary): "You have lost the fight.",
		# no experience, the combat result 0x80; the pile follows (the second seed of check 794's fight, DOSBox cv117d).
		_mirror_lost = true
		_after_fight([], "YOU HAVE LOST THE FIGHT.")
		return
	if _arena and _duelist != null:
		# The arena (lab 2026-11-11): no experience for the double and none of its gear;
		# the duelist gets 100 experience per level (Thrender Grone, a 2nd-level fighter,
		# 200; Bakshi, 1st level in three classes, 100), through the class adjustments as any
		# fight's share (combat lane, Combat Chat 30: main's 3:11 ready check, THRENDER GRONE at
		# level 1 with 18 strength: 48 -> 158 in the original, ours had 148).
		_arena = false
		var top := 1
		for c in 8:
			top = maxi(top, _duelist.level_in(c))
		_duelist.gain_experience(100 * top)
		_after_fight([], "YOU HAVE WON THE DUEL.\n\nTHE DUELIST RECEIVES %d\n\nEXPERIENCE POINTS." % (100 * top))
		return
	var beaten := _combat.defeated()
	# Combat Chat 15 (Player 11's fallen NPC; DOSBox, p11t1): a party member who fought on the monsters'
	# side (record 0x10E = 1: DIRTEN, saved so) is a monster figure at the fight's end: his money and
	# items go to the pile with the monsters' (0x557E, already in defeated()) and he leaves the party
	# (0x672A removes every figure on side 1). Seen: the original's list after the fight has six members.
	for m in _combat.turned_members():
		_party.erase(m)
		_vm.party_changed = true
	_vm.selected = clampi(_vm.selected, 0, maxi(_party.size() - 1, 0))
	_vm.list_lit = _vm.selected
	# A duel keeps its own rule (Spoils.award's `only`: the share over every standing member, Player 18's p18a3).
	_after_fight(beaten, "THE PARTY HAS WON.", _combat.dropped_items(), _combat.paid_members() if _duelist == null else null)


## Experience and treasure: from the defeated monsters and the event's TREASURE, then the
## results and treasure screens; the script carries on when they close.
## `paid`: a won fight's members still in it (Combat.paid; GAME.OVR 0x58D3 pays only those, before the fight's end
## stands the cured fallen up: Combat Chat 53); null elsewhere: every member able to fight.
func _after_fight(defeated: Array, won_text: String, field_items: Array[GameItem] = [], paid: Variant = null) -> void:
	_place_left = []     # the walking screen after a fight is drawn whole
	_vm.place_drawn = {}
	var coins := []
	var list_id := 255
	if _fight_treasure.size() >= 8:
		coins = _fight_treasure.slice(0, 7)
		list_id = int(_fight_treasure[7])
	var found: Array[GameItem] = _fight_made.duplicate() if list_id >= 128 else _item_list(list_id)
	_fight_made = []
	# The LOOT page names each item from its name words, as the shop and VIEW do (P158, main chat 162, DOSBox at 3:8's
	# Bivant reward: TWO-HANDED SWORD +1 +3 VS UNDEAD; the record's own cached name says "vs. Undead", and others differ
	# more: ITEM4 block 30's "Clerical Scroll of Restoring Level(s)" is a CLERICAL SCROLL WITH 2 SPELLS by its words).
	for it in found:
		it.name = ItemNames.shared(_game_path).name_of(it)
	# A thrown weapon that lands (the stack's last, its type flagged thrown and melee) goes to the pile's head when it
	# is thrown (GAME.OVR 0x14200-0x1425D), after the TREASURE's items were put there and before the fight's end puts
	# the defeated figures' items at the head (0x571E): so the field's items come between the two, the last thrown
	# first (DOSBox, chat 147: DORN's HAND AXE, then LIRA's SPEAR at the 4:2 ghouls: LOOT lists SPEAR, HAND AXE).
	var pile: Array[GameItem] = []
	for it in field_items:
		pile.push_front(it)
	pile.append_array(found)
	found = pile
	# Pools (game.json no_items_cell; Combat 251's request, main chat 326): the script's no-combat-items cell is bank 0
	# 0x1E, read when the pile is gathered and cleared at the fight's end (Talonius' Pools postcbt.pas DetermineLootExp and
	# PostCombat, read only); Pool's, Curse's and Silver's 0x6DE3 (GAME.OVR 0x567D), cleared by _clear_fight_mods.
	var keep_items := _vm.read_byte(0x6DE3) != 1
	var no_items := String(GameData.game().get("no_items_cell", ""))
	if no_items != "":
		var icell := EclScript.to_engine(no_items.hex_to_int())
		keep_items = _vm.read_var(icell) != 1
		_vm.write_var(icell, 0)
	var spoils := Spoils.gather(defeated, coins, found, keep_items, field_items.size())
	var hidden := _hirelings_take_shares(spoils)
	var standing: Array = []
	for m in _party:
		if m.can_fight() if paid == null else (paid as Array).has(m):
			standing.append(m)
	# Death Knights (game.json no_xp_cell; Combat 234): with the script's no-XP cell set nobody gains and the summary has
	# no experience lines; the cell is cleared at the fight's end (Talonius' Silver Blades postcbt.pas AwardExperience,
	# PostCombatSummary, PostCombat, read only). DOSBox: Cerberus' rug (ECL3.80 0x91B8 writes it before TREASURE 1000
	# steel: no lines, Combat 233 f/v0) and its armory (no write: 800 each, 1000 steel x 2 and the items' 9 pluses x 400
	# over seven, lab combat234 f/cz2).
	var xp_lines := true
	var no_xp := String(GameData.game().get("no_xp_cell", ""))
	if no_xp != "":
		var cell := EclScript.to_engine(no_xp.hex_to_int())
		xp_lines = _vm.read_var(cell) == 0
		_vm.write_var(cell, 0)
	var share := spoils.award(standing, _duelist) if xp_lines else 0
	_duelist = null
	for m in _party:
		m.recalculate(_types)
	# The chest (lab: PIC block 1); Silver Blades' hoard, PIC 60 (game.json loot picture; Talonius' Silver Blades charhlp.pas
	# DisplayNoncombatInterface, read only; DOSBox main chat 260, data/c260/st260/op/o09.png; Combat Chat 170).
	_treasure.picture = _event_picture(255, int(GameData.game().get("loot", {}).get("picture", 1)))
	_sync_shell()
	_msg_log.fight_line(won_text)       # P58: the results page's lines
	if xp_lines:
		_msg_log.fight_line("EACH CHARACTER RECEIVES %d EXPERIENCE POINTS." % share)
	_treasure.open(spoils, _party, won_text, share, hidden, xp_lines)


## Silver Blades' vault (main chat 255; Talonius' Silver Blades vault.pas PoolVault, read only): the save folder's vault
## file (game.json vault file) read into the spoils, seven 32-bit coin totals then the 67-byte items (a bundle's contents
## after it), none when there's no file; Combat's vault screen over the script's picture; written back whole at EXIT.
var _vault_spoils: Spoils = null
## Death Knights (game.json vault file "VAULT%s.DAT", temp_file, coins, item_size; Combat 213; Talonius' Pools of Darkness
## saveload.pas LoadVault / WriteVaultFile, read only; DOSBox: the outpost's bank, SAVE\\TMPVAULT.DAT 75 bytes after a
## deposit): the loaded slot's file until the vault is first written, the temp file after; its coin totals are the
## money kinds `coins` (three: steel, gems, jewelry), then items of item_size bytes. Silver Blades: VAULT.DAT, seven coins.
var _vault_letter := "A"
var _vault_dirty := false


func _vault_path(writing := false) -> String:
	var v: Dictionary = GameData.game().get("vault", {})
	var name := String(v.get("file", "VAULT.DAT"))
	if v.has("temp_file") and (writing or _vault_dirty):
		name = String(v.temp_file)
	elif name.contains("%s"):
		name = name % _vault_letter
	return GameData.save_folder(_game_path).path_join(name)


## Death Knights' SAVE writes the slot's vault too (Combat 224; Talonius' Pools saveload.pas SaveGame, read only; the
## original's ten slots all hold the one vault, 138 bytes, saved after the deposit in E): after a deposit the temp file
## becomes VAULT<letter>.DAT; else a save to another letter copies the loaded slot's vault there (nothing in it: the
## coin totals only, as zeros). The vault's letter is the new slot's from then on.
func _save_vault(letter: String) -> void:
	var v: Dictionary = GameData.game().get("vault", {})
	if not v.has("temp_file") or not String(v.get("file", "")).contains("%s"):
		return
	letter = letter.to_upper()
	var dst := GameData.real_path(GameData.save_folder(_game_path).path_join(String(v.file) % letter))
	if _vault_dirty:
		var tmp := GameData.real_path(_vault_path(true))
		if FileAccess.file_exists(tmp):
			if FileAccess.file_exists(dst):
				DirAccess.remove_absolute(dst)
			DirAccess.rename_absolute(tmp, dst)
	elif _vault_letter != letter:
		var d := GameData.read_bytes(_vault_path()) if GameData.exists(_vault_path()) else PackedByteArray()
		if d.is_empty():
			d.resize(_vault_coins().size() * 4)
		var f := FileAccess.open(dst, FileAccess.WRITE)
		if f != null:
			f.store_buffer(d)
			f.close()
	_vault_letter = letter
	_vault_dirty = false


func _vault_coins() -> Array:
	return GameData.game().get("vault", {}).get("coins", [0, 1, 2, 3, 4, 5, 6])


func _vault_item_size() -> int:
	return int(GameData.game().get("vault", {}).get("item_size", RecordMap.item_size()))


func _open_vault() -> void:
	var sp := Spoils.new()
	var d := GameData.read_bytes(_vault_path()) if GameData.exists(_vault_path()) else PackedByteArray()
	var coins := _vault_coins()
	if d.size() >= coins.size() * 4:
		for k in coins.size():
			sp.money[int(coins[k])] = d.decode_s32(k * 4)
		sp.items = GameItem.list_from(d.slice(coins.size() * 4), _vault_item_size())
		for it in sp.items:
			it.name = ItemNames.shared(_game_path).name_of(it)
	_vault_spoils = sp
	for m in _party:
		m.recalculate(_types)
	_treasure.picture = _event_image if _event_image != null else _event_picture(255, 1)
	_sync_shell()
	# The place line with SEARCH as the shops' (DOSBox main chat 256: "7,9 S 12:58 SEARCH" under the vault's picture).
	# Death Knights' vault keeps the lit member (Pools' PoolVault: GDVars.currentChar, read only; DOSBox, the bank:
	# BOO BEGONE lit before YES and in the vault, lab combat213 o_bk1, o_bk2); Silver Blades' opens on the first, as before.
	var who := _vm.selected if bool(GameData.game().get("vault", {}).get("deposit_words", false)) else 0
	_treasure.open_vault(sp, _party, _place_line() + (" SEARCH" if _searching else ""), who)


func _close_vault() -> void:
	var sp := _vault_spoils
	_vault_spoils = null
	var out := PackedByteArray()
	var coins := _vault_coins()
	out.resize(coins.size() * 4)
	for k in coins.size():
		out.encode_s32(k * 4, sp.money[int(coins[k])])
	var stride := _vault_item_size()
	for it in sp.items:
		var r := it.to_record().slice(0, GameItem.SIZE)
		r.resize(stride)
		out.append_array(r)
		out.append_array(it.get_meta(GameItem.BUNDLE_META, PackedByteArray()))
	var f := FileAccess.open(GameData.real_path(_vault_path(true)), FileAccess.WRITE)
	if f != null:
		f.store_buffer(out)
		f.close()
		_vault_dirty = true
	for m in _party:
		m.recalculate(_types)
	if _treasure._who >= 0 and _treasure._who < _party.size():
		_vm.selected = _treasure._who
		_vm.list_lit = _vm.selected
	_message.text = ""
	_vm.close_vault()
	_after_vm()
	_show()


func _on_treasure_closed() -> void:
	if _vault_spoils != null:
		_close_vault()
		return
	_loading_starts()
	for m in _party:
		m.recalculate(_types)
	_fight_treasure = []
	_message.text = ""
	# The member lit on the treasure screen stays the selected one (Player 16's p16d1: ELWEN lit at its EXIT,
	# the next camp's Home lights CEDRIC; ours went back to the first).
	if _treasure._who >= 0 and _treasure._who < _party.size():
		_vm.selected = _treasure._who
		_vm.list_lit = _vm.selected
	var starts := _vm.sprite_starts
	_vm.end_combat(129 if _fled else (0x80 if _mirror_lost else 0))
	_fled = false
	_mirror_lost = false
	# Main chat 220 (check 870, DOSBox: the Cave of the Dracolich's casks, DO YOU WANT TO TRY FOR ANOTHER? over the 3D
	# view; ours kept the salamanders' picture): a treasure-only COMBAT ends as a fight, shop or temple does, on the
	# walking screen (both games' EclCombat, Talonius' rebuilds, read only): the script's picture is gone.
	# Combat 221 (DOSBox lab combat221 f/g17: Death Knights' ECL2.49 0x896E COMBAT, then SPRITE_START 64, 0, 255, 0 and
	# SIR GARREN's menu over his figure): a figure the script starts after the fight stays; ours took it down here.
	var spr := _vm.sprite_id
	_drop_event_picture()
	if _vm.sprite_starts != starts:
		_vm.sprite_id = spr
	_after_vm()
	_show()


## Every monster record in MON1CHA..MON8CHA, for the monster sheets.
func _all_monsters() -> Array[PartyMember]:
	var out: Array[PartyMember] = []
	for n in range(1, 9):
		var path := _game_path.path_join("MON%dCHA.DAX" % n)
		if not GameData.exists(path):
			continue
		var dax := DaxFile.open(path)
		for id in dax.ids():
			var m := PartyMember.load_monster(_game_path, n, id)
			if m != null:
				m.name = "%s  (MON%d block %d)" % [m.name, n, id]
				m.recalculate(_types)
				out.append(m)
	return out


func _on_shop_closed() -> void:
	for m in _party:
		m.recalculate(_types)
	# The last buyer stays selected (Combat Chat 23: the shop moves the one selected member; Player 19's p13a1).
	if not _party.is_empty():
		_vm.selected = clampi(_shop.buyer(), 0, _party.size() - 1)
		_vm.list_lit = _vm.selected
		_vm.selected_creature = -1
	_message.text = ""
	_vm.close_shop()
	# Pools (game.json shop close_keeps_picture; Combat 239): the shop's EXIT draws nothing, so the shop's PIC stays
	# behind the script's next text (Talonius' Pools shop.pas ShopMainMenu, read only; DOSBox main 307 data/c307/pd307
	# buy_p163b_phlan_camp k158: Ohlo's PIC behind 'THANK YOU AND GOOD DAY.'). Pool's redraws the 3D view.
	if not _closing_keeps_picture() and not bool(GameData.game().get("shop", {}).get("close_keeps_picture", false)):
		_drop_event_picture()
	_after_vm()
	_show()


## Loads the event script for the current map (when it changes) and runs its init.
func _ensure_area_script() -> void:
	if _vm_map == _map_index or _off_3d():     # Curse's overland: ECL1 runs with no area map (main chat 191)
		return
	if bool(GameData.game().get("map_127_none", false)) and _vm.ecl != null and _vm.area_map.size() == 3 \
			and int(_vm.area_map[0]) == 127:
		return     # Champions (main chat 269): the running block loaded no map (its outposts, the overland)
	if bool(GameData.game().get("maps_by_load_files", false)) and _vm.ecl != null and _vm.area_map.is_empty():
		return     # Death Knights (Combat Chat 210): no map until the running block's LOAD_FILES names one

	_vm_map = _map_index
	var e: Dictionary = _maps[_map_index]
	var file_no := int(String(e.file).trim_prefix("GEO").trim_suffix(".DAX"))
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % file_no))
	var block_id := -1
	if ecl != null:
		if ecl.blocks.has(e.id):
			block_id = e.id
		else:
			for id in ecl.ids():
				if _script(file_no, id, ecl).loads_map(e.id):
					block_id = id
					break
	if block_id < 0:
		_vm.ecl = null
		return
	_enter_script(file_no, block_id, false)


## Switches to another ECL block (NEW_ECL or area change) and runs its init.
## Death Knights' LOADING...PLEASE WAIT (game.json loading_line; Combat 212, the Lead's answer 2026-12-23 03:37: draw it as
## the original): START.EXE 0xF561 prints it green on row 24 as a file loads (a new script block, the area after a
## fight's results); it stays until a menu or prompt takes row 24 (DOSBox: lab combat212 film/fight2.mkv, frames
## 0123-0137: after CONTINUE BATTLE? NO, after the results page's Enter and through the walk to YES NO).
var _loading24 := false


func _loading_starts() -> void:
	if bool(GameData.game().get("loading_line", false)):
		_loading24 = true


func _enter_script(file_no: int, block_id: int, follow_map: bool = true, arrive: bool = false, loading: bool = false, image := PackedByteArray(), defer := false) -> void:
	_square_kept = false
	_loading_starts()
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % file_no))
	if ecl == null or not ecl.blocks.has(block_id):
		# Look in the other script files.
		ecl = null
		for n in range(1, 9):
			var other := DaxFile.open(_game_path.path_join("ECL%d.DAX" % n))
			if other != null and other.blocks.has(block_id):
				ecl = other
				file_no = n
				break
	if ecl == null:
		_message.text += "\n[script %d not found]" % block_id
		_vm.ecl = null
		return
	if arrive and not loading and not defer:
		_menu_was_wild = _vm_block in _wild_blocks()   # 0x49F9 = 0x49FA, the area left (GAME.OVR 0x3F2B)
	_deferred_prev_block = _vm_block
	_deferred_arrival = false
	_deferred_then_arrive = false
	_vm_file = file_no
	_vm_block = block_id
	_step_from = Vector2i(-1, -1)
	_arrival_on_move = false
	_arrival_pending = false
	# A step through the map's edge (the leaving script's CALL 0xC01E) ends on the new area's
	# edge square, as a jump straight to a square does (boats, gates; lab, chat 8): the step
	# doesn't carry on into the new area (chat 51, DOSBox and differential check 38: 8:29 15,11 E
	# arrives in the Slums at 0,11 and 2:20 0,4 W in Kuto's Well at 15,4, no minute passing;
	# Player 18's 54 crossings agree).
	# After a NEW_ECL the original (GAME.OVR 0x3EFA) runs the new block's init, then its on-move
	# (0x3FFF) and, unless that moves on again, the square's event (0x400E), whatever started it:
	# a step, a square's event (the closing scene into New Phlan: its on-move sets the sky,
	# 0x49FD/E, differential check 5) or a menu. A new game or a load goes through the main
	# loop (0x403E) instead: the init, then the adventure menu.
	var from_step := arrive and (_pending_move >= 0 or _by_new_ecl)
	_arrive_by_script = _by_new_ecl
	_by_new_ecl = false
	if arrive:
		# The leaving script may have moved the party (CALL 0xC01E steps through the edge).
		_pos = Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
		_facing = (_vm.read_byte(EclVM.PARTY_DIR) & 3) as DungeonView.Dir
	# A loaded game runs the script image it saved (tables as they stood), not the block as
	# shipped: the original's main loop skips its block load (GAME.OVR 0x7814) while 0x49F8,
	# set by LOAD at 0x19D91, is 1, and runs the init from the image in memory.
	_vm.load_script(image if not image.is_empty() else ecl.blocks[block_id], "%d:%d" % [file_no, block_id])
	# Entering an area zeroes ECL 0x4A00-0x4A1F, the scripts' per-visit bytes (the Slums'
	# greeting 0x4A00, Sokal Keep's dead elf, City Hall's "visited this time" 0x4A01 that
	# keeps the clerk from looking for rewards). 0x4A20-0x4AFF carries over from area to
	# area. Lab, chat 8: a save with 0x4A01-0x4A3F all 0x11, entering New Phlan from the
	# Slums, saved again: 0x4A00-0x4A1F were 0 (0x4A17 = 1, set by New Phlan's init) and
	# 0x4A20-0x4A3F still 0x11; leaving City Hall and coming back made the clerk check for
	# rewards again. Chat 6's evidence agrees (Kuto's Well's 0x4A23 survived trips away).
	# A loaded save keeps them for its init (lab, chat 16: a game saved down Kuto's Well, 0x4A10 = 1,
	# loads in the original down the well: 8:29's init loads map 32 when 0x4A10 is 1; zeroed, it
	# loaded the top, map 29).
	# Main chat 191 (check 705; Talonius' Curse eclvm GameLoop and NewEclDone, eclmenu EclInit, read only): the zeroing
	# below is skipped while the load's flag stands, until the loaded block's init returns to the walking loop. ECL1's
	# init is the whole overland, so every NEW_ECL from it (a journey through block 80) keeps them: DOSBox, a TRAIL
	# from Voonlar to Shadowdale after a load kept 0x4C06 (the journey's hours, 6) and 0x4C08 (2).
	if not loading and not _load_chain:
		for a in range(0x4A00, 0x4A20):
			_vm.write_byte(a, 0)
		# Main chat 166: and 0x6E79-0x6E82, the scripts' scratch cells (menu answers, the encounter's draws), in the same
		# step (Talonius' Pool v1.3 EclInit). DOSBox: check 2's start (0x6E7F 1, 0x6E80 2), one step from 2:20 into 6:25
		# (whose scripts never write either): both 0 (lab data/c166/bank/o2step); a load keeps them (o17load).
		for a in range(0x6E79, 0x6E83):
			_vm.write_byte(a, 0)
		# Main chat 309 (Pools, content/pools/ecl.json init_zeroes; Talonius' Pools eclmenu.pas EclInit and types.pas
		# TAreaState, read only: bank 0's offsets 0x96-0xC7, ECL 0x97-0xC8). *Seen*: pdlab from p164f_thar_rested, the
		# overland's search wrote the party's row (1) into [00C1]; Taydome's Keep's LEAVE (ECL1.22 0x82DF) went back to
		# the overland, so [00C1] was 0 there; ours kept 1 and retreated into the keep.
		var zr = EclScript.rule_value("init_zeroes")
		if zr is Array and zr.size() == 2:
			for a in range(String(zr[0]).hex_to_int(), String(zr[1]).hex_to_int() + 1):
				_vm.write_byte(a, 0)
	# The same routine zeroes the rest period and percent on every block load, a loaded game's too (v1.3 EclInit); ENCAMP
	# doesn't: the area's on-rest sets them, and a path of it that writes neither keeps the last camp's (main chat 166).
	_vm.write_byte(REST_PERIOD, 0)
	_vm.write_byte(REST_PERCENT, 0)
	# And the head cell: no portrait, so a PICTURE shows its PIC (v1.3 EclInit; Talonius' Curse EclInit, read only).
	# Main chat 204, P170 (DOSBox: Curse's opening at 7,13 E, PICTURE 10 the arm with the patterns, lab data/c204/p170
	# o4 and o5): ours kept the save's 0x6DE1 and drew a portrait's head instead.
	if not EclScript.rule("no_picture_head"):
		_vm.write_byte(EclVM.PICTURE_HEAD, 255)    # Death Knights' EclInit leaves the cell (Combat 223: its saves hold 0)
	# GAME.OVR 0x7792, the same routine (before the loading test): 0x49E6 = 1. The wilderness
	# bands' scripts set it to 0 while the wilderness view is up and back to 1 at their sites; the
	# encounter menu offers ADVANCE only while it is set (chat 18, EclVM._show_encounter_menu).
	_vm.write_byte(EclVM.VIEW_3D, 1)
	# The same routine (GAME.OVR 0x7689, no branch before 0x771B) clears 0x49E5 on every area
	# entry: the anti-magic flag the ruined castle's init sets ("YOU SENSE AN ANTI-MAGIC SHELL",
	# 8:16 0x9BEE; tested at 0x9F59, 0xAFF6, 0x17BB2, 0x21FD6). Differential check 7 (chat 22):
	# ours kept it after leaving the castle.
	_vm.write_byte(0x49E5, 0)
	if arrive:
		_vm.write_byte(EclVM.MOVEMENT_BLOCK, 0)     # the leaving script's stop doesn't carry over
	_sync_position_to_vm(_facing)
	if defer:
		# GAME.OVR 0x1918-0x19A5: NEW_ECL writes the block left to 0x49F2, loads the new block (0x7814)
		# and enters the area (0x7689), then sets 0x442F; the main loop runs the arrival later. The
		# view and the menu stay as they were (DOSBox, chat 59: 7:17's camp after the waves).
		_vm.write_byte(CURRENT_BLOCK, _deferred_prev_block)
		_deferred_arrival = true
		return
	_init_and_arrive(block_id, follow_map, arrive, loading, from_step)


## The pending arrival (Q26 (a)): the loaded block's init, on-move and square event, as a NEW_ECL's.
func _arrive_deferred() -> void:
	_deferred_arrival = false
	_menu_was_wild = _deferred_prev_block in _wild_blocks()
	_by_new_ecl = false
	_init_and_arrive(_vm_block, true, true, false, true)


## The second half of _enter_script: the new block's init, then (arriving) its on-move and event.
func _init_and_arrive(block_id: int, follow_map: bool, arrive: bool, loading: bool, from_step: bool) -> void:
	_jump_next = true
	# Pools (rule new_ecl_keeps_text; main chat 317, *seen*: pdlab data/g317/pd/tp1_H_tp k30-k31, the Testing Ground's pen
	# at 2,10: YOU FREE THEM. ... GLEE., NEW_ECL 86's riddle printed after it, NEW_ECL 81's THEY RUN FROM THE PEN. after
	# that, paged; ours started each block's text afresh): a script's NEW_ECL leaves the box and the printer's cursor as
	# they were (Talonius' Pools eclvm.pas EclNewEcl, eclmenu.pas EclInit and LoadEclScript, read only: no clear).
	_vm.clear_output(_arrive_by_script and not loading and EclScript.rule("new_ecl_keeps_text"))
	_vm.area_map = []
	_start_no_map = false
	var from_wild := _vm.on_overland and arrive
	# Main chat 194 (DOSBox, check 712: Tilverton's guild to the sewers): in Curse an area entered from another 3D
	# area keeps the old view on screen while the init waits (the sewers' entry text over the guild's door); the new
	# view comes once the init is done, or at its CALL that redraws the view (ECL2.4's before "YOU ARE ENTERING THE
	# HIDEOUT.", check 713). Only an entry from the overland redraws once the init has loaded both its map
	# and its walls (Talonius' Curse eclvm.pas, read only: the redraw asks the overland as the state before).
	_arrival_held = null
	if arrive and not loading and not from_wild and _view_img != null and not _vm.on_overland \
			and GameData.game().get("arrival_view_after_init", false):
		_arrival_held = _view_img
		_arrival_calls = _vm.redraw_calls
	_vm.begin_arrival()
	if _arrive_by_script and arrive and not loading and not _vm.on_overland and EclScript.rule("exit_keeps_list") \
			and _vm.list_lit >= 0 and _vm.list_lit < _party.size():
		# Main chat 238 (DOSBox, check 1172: Yulash's 11,0 north into the Pit, FAELAR lit by the sinkhole's damage):
		# the new block's init types its pages under the list as the leaving script left it; the original draws the
		# list again only when the arrival is done (Talonius' Curse eclvm.pas NewEclDone, read only: the kept member
		# back, DisplayParty). Ours lit the walking member from the first page.
		_vm.after_lit = _vm.list_lit
		_vm.arrival_list = true
	_arrive_by_script = false
	_vm.arrival_pick = _vm.selected    # NewEclDone saves the current member (main chat 282; EclVM.arrival_pick)
	_arrival_keeps_line = arrive and not loading and not from_wild    # EclVM.arrival_keeps_line (main chat 283)
	_vm.start(4)
	if from_wild and not _vm.on_overland and not _vm.text_changed:
		# Chat 119 (DOSBox, check 127's start: Phlan's east edge on the wilderness map, NORTH or SOUTH into 3:14 at
		# 15,4 W): the 3D screen comes up with an empty text box; ours kept the wilderness's text there.
		_message.text = ""
	# The original writes the area's block number to 0x49F2 once its init has run (GAME.OVR
	# 0x192F, 0x40D6); many inits test it ("already here": a loaded game) and then skip
	# placing the party, resetting the clock and the like. A LOAD leaves the saved value (chat 61,
	# DOSBox: a lab jump save in 2:20 holding 0x49F2 = 1 still reads 1 after loading; a real save
	# always holds its own block).
	if not loading:
		_vm.write_byte(CURRENT_BLOCK, block_id)
	# The init script may load a different map and place the party.
	if follow_map and not _vm.on_overland and not _vm.area_map.is_empty() and _vm.area_map[0] < 127:
		for i in _maps.size():
			if _maps[i].id == _vm.area_map[0]:
				_no_map = false
				_map_index = i
				# Loading the area again brings back its doors as the data has them (a bashed
				# door stays open only until then, as in the original).
				_maps[i].map = GeoMap.decode(_maps[i].block)
				_vm_map = i
				break
	_area_map_seen = _vm.area_map.duplicate()
	_pos = Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
	_facing = (_vm.read_byte(EclVM.PARTY_DIR) & 3) as DungeonView.Dir
	_synced = Vector3i(_pos.x, _pos.y, int(_facing))
	_place_left = [] if _place_left_text == "" else [_place_left_text, [_pos, _facing, _map_index]]
	_place_left_text = ""
	# Chat 121 (GAME.OVR 0x19BA): the place line as the arrival's redraw drew it, when the init then changed 0x49FB
	# (DOSBox: 8:13 from the band shows "6,15 N 12:50" though its init sets 0x49FB, then "W 12:50" at a turn; the
	# pyramid and Valjevo's castle set it before their LOAD_AREA_MAP and show no square at once).
	# Not when the init called the refresh after that redraw: it drew the line again (place_drawn; main chat 204,
	# DOSBox: Curse's 3.21 sets 0x49FB, then CALL 0x2E10: "E 09:27" at once).
	if _place_left.is_empty() and not _vm.on_overland and _vm.arrival_hide >= 0 and _vm.arrival_at.size() == 3 \
			and (_vm.arrival_hide != 0) != (_vm.read_byte(NO_COORDINATES) != 0) and _vm.redraw_calls == _vm.arrival_calls:
		var at: Array = _vm.arrival_at
		var line := "%s %s" % ["NESW"[int(at[2])], GameClock.text(_vm)]
		if _vm.arrival_hide == 0:
			line = "%d,%d %s" % [int(at[0]), int(at[1]), line]
		_place_left = [line, [_pos, _facing, _map_index]]
		_vm.place_drawn = {}
	_vm.arrival_hide = -1
	_walls_for = -1
	_pending_move = -1
	_vm.write_byte(EclVM.LEAVING_MAP, 0)
	for a in [DOOR_TRY_BASH, DOOR_TRY_PICK, DOOR_TRY_KNOCK]:
		_vm.write_byte(a, 1)
	if arrive and _vm.state in [EclVM.State.DONE, EclVM.State.IDLE]:
		if _arrival_event(from_step):
			return
	elif arrive and _vm.state != EclVM.State.NEW_ECL:
		# The init stopped for the player (a menu, a text to read: Rolf's tour, 3:0's init when
		# 0x4AC5 is 0). The original's arrival (GAME.OVR 0x3EFA) still goes on to the on-move
		# script and the square's event once the init ends, on the square the init left the
		# party on (lab, chat 36: after "OUR TOUR IS ENDED" DOSBox shows 0,4's gateway text,
		# 0xAAD8). _after_vm runs it when the init is done.
		_arrival_after_init = from_step
		_arrival_pending = true
	_after_vm()


## The arrival on a new area's square after its init (see _enter_script): the on-move script
## when a step or NEW_ECL brought the party, then the square's event. True when it has handed
## over (shown something or moved on): the caller returns.
func _arrival_event(from_step: bool) -> bool:
	# As in the original, the square arrived on runs its event (New Phlan's gateway
	# text when coming in from the Slums).
	_sync_position_to_vm(_facing)
	# Main chat 198 (DOSBox, check 736: Zhentil Keep's arena bar, ECL4.35, NO to the gamble: NEW_ECL 32, whose init
	# only clears 0x4AE4): once the new block's init is done the original redraws the 3D view before the on-move and
	# the square's event (Talonius' Pool and Curse eclvm.pas NewEclDone, DisplayMapView; read only), so the sign's
	# text shows over the street. Ours kept the barkeeper's picture up.
	if not _vm.on_overland:
		_event_image = null
		# Main chat 313 (Pools, *seen*: pdlab from p175h_web_arrival, the Web's drider at 6,4, SPRITE_START 41 with no
		# portrait, then ECL1.85's quote and NEW_ECL 83: frames wb1 k06-k07 show the view without the figure): the same
		# DisplayMapView takes a figure standing in the view away too. Ours kept the drider.
		_vm.sprite_id = -1
	if from_step:
		# The step goes on in the new area, starting again with its on-move script (lab,
		# chat 13: a step that enters Podol Plaza shows its "HOW WILL YOU PROCEDE?" menu
		# at once, before the square's own event, which follows it: chat 55).
		var before := _vm.text
		_step_from = _pos
		_arrival_on_move = true
		_vm.start(0)
		var shown := _vm.text.strip_edges() != "" and _vm.text != before
		if not _vm.state in [EclVM.State.DONE, EclVM.State.IDLE]:
			_after_vm()     # the event follows when the on-move is done (_after_vm)
			return true
		_arrival_on_move = false
		if not shown:
			_vm.text = before
		# Main chat 207 (DOSBox, Curse 5.53 from 1.80's SEARCH AREA: the init puts the party at 2,8 W facing a maze door,
		# and the on-move at once sends it through (ECL5.53 84CF: 0xC04B / 0xC04C from the table, CALL 0x2E10); the
		# original's first walking view is the new square). Ours wrote the init's square back before the square's event.
		_jump_next = true
		_adopt_position_from_vm()
	_arrival_square_event()
	return false


## A script's NEW_ECL (not a load or the overland): the arrival's square script keeps the step's line (main chat 283).
var _arrival_keeps_line := false


## The arrival's last part: the square's event (GAME.OVR 0x400E), keeping the box's text when
## the event prints nothing.
func _arrival_square_event() -> void:
	_sync_position_to_vm(_facing)
	var keep := _vm.text
	_vm.arrival_step = _vm.arrival_pick >= 0
	_vm.arrival_keeps_line = _arrival_keeps_line
	_arrival_keeps_line = false
	_vm.start(1)
	if _vm.text == "" and not _vm.text_changed:
		_vm.text = keep


## Main chat 226 (Combat 131's check 908; Talonius' Curse portrait.pas LoadAnimation and eclmenu.pas DisplayMonster,
## read only): Curse loads an arriving figure's PIC from the current disk's PIC<n>.DAX only (the disk is the script set,
## 0x6E12's); a block that isn't there prints PIC not found in yellow on row 24 (DisplayAndPause), waits for a key and
## draws nothing, so the figure stays in the view. ECL5.51 B071's owl bears (PIC 49 is in PIC4, not PIC5). Ours took the
## block from any PIC file. The VM asks this at the SPRITE_ADVANCE (EclVM.pic_missing; content/curse/ecl.json
## pic_own_disk), keeps the figure (figure_kept) and waits (pic_pause) until a key.
var _pic_missing := false


func _pic_not_found(id: int) -> bool:
	var name := "PIC%d.DAX" % _pic_disk(id)
	if not _dax_cache.has(name):
		var p := _game_path.path_join(name)
		_dax_cache[name] = DaxFile.open(p) if GameData.exists(p) else null
	var dax: DaxFile = _dax_cache[name]
	return not (dax != null and dax.blocks.has(id))


## The disk a PIC picture comes from: the script's own, or the game's fixed one for that id (content/<game>/game.json
## pic_disks). Main chat 258 (Talonius' Silver Blades portrait.pas LoadAnimation, read only; DOSBox, save C at ECL1.33's
## 5,5 with the small red dragons' flag cleared: the figure walks up and PIC4's dragon is drawn, no PIC not found, frame 0
## pixel for pixel, lab data/c258/pic258/o1, o2): Silver Blades loads PIC 6, 59, 60, 66, 69, 71 and 89 from PIC4 and
## 1, 17, 27 and 77 from PIC5 whatever the disk; ours' PIC not found test looked in PIC<disk> only and stopped there.
func _pic_disk(id: int) -> int:
	var fixed: Dictionary = GameData.game().get("pic_disks", {})
	return int(fixed.get(str(id), _vm_file))


## Frames of sprite `id` (SPRIT files, preferring the current script's file number).
func _sprite_frames(id: int) -> Array:
	var key := "%d:%d" % [_vm_file, id]
	if _sprite_cache.has(key):
		return _sprite_cache[key]
	var frames := []
	var order := [_vm_file]
	for n in range(1, 9):
		if n != _vm_file:
			order.append(n)
	for n in order:
		var name := "SPRIT%d.DAX" % n
		if not _dax_cache.has(name):
			_dax_cache[name] = DaxFile.open(_game_path.path_join(name))
		var dax: DaxFile = _dax_cache[name]
		if dax != null and dax.blocks.has(id):
			frames = EgaPicture.vga_anim_frames(dax.blocks[id]) if EgaPicture.vga_game() \
					else EgaPicture.frame_indices(dax.blocks[id])
			break
	_sprite_cache[key] = frames
	return frames


## An event picture: a head and body portrait when a head is set, else a PIC picture.
func _event_picture(head: int, id: int) -> Image:
	var img := Image.create_empty(DungeonView.SIZE, DungeonView.SIZE, false, Image.FORMAT_RGB8)
	if head != 255:
		_pic_drawn = false     # chat 163: a portrait stops the menus' picture turning until a step (see _pic_drawn)
		var h := _find_picture("HEAD", head)
		var b := _find_picture("BODY", id)
		if h != null:
			img.blit_rect(h, Rect2i(Vector2i.ZERO, h.get_size()), Vector2i.ZERO)
		if b != null:
			img.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(0, 40))
		return img
	var p := _find_picture("PIC", id)
	if p == null:
		return img
	if EclScript.rule("new_ecl_stops_picture_turn"):
		_pic_drawn = true     # Pools: ShowPicture and DisplayMonster set the menus' animate flag (see State.NEW_ECL)
	_start_picture_animation(id)
	return _anim_frames[0] if _anim_frames.size() > 1 or not _pic_preset.is_empty() else p


# --- Animated event pictures ----------------------------------------------------------------
# An event's PIC block with several frames animates in the view as in the original: the first
# frame, then each later one laid over it by XOR (EgaPicture.xor_frames; lab, chat 10: the
# camp's fire), each shown for its delay (units of about 0.11 s, as the camp fire measured).
# Main chat 158: the original turns the frames only inside its menu routine, for the menus whose caller asks
# (GAME.OVR 0x2CD72; a script's MENU_HORIZONTAL 0x1F78 and ENCOUNTER_MENU 0x2F20 do while a PIC picture is up,
# DS:0x84E0 / 0x84E1), counting each frame's delay from the menu's start (0x2CD01); while a text types, at
# MENU_VERTICAL, PARLAY, WHO, a DAMAGE's PRESS or the walking menu the frame stands. DOSBox, 1:18's auction
# (PICTURE 16, six frames; DS:0x6ABF watched): frame 1 through the typing, turning at PRESS <ENTER>, still at
# DO YOU WISH TO:. Ours turned them all the time.
const ANIM_POLL := 0.02
const BIOS_TICK := 0.0549
var _anim_elapsed := 0.0
## Main chat 308 (pdlab, Pools' PIC 7 at ECL1.82's pets, 0x9C39, from p180_torturer: frames 0, 1, 2 for 1.0, 0.3 and
## 0.3 s, delays 10, 3, 3): the time a frame has stood is the clock's, not the polls counted. One poll of ANIM_POLL
## fires at most once a drawn frame (every second frame at 60 fps), so counting polls ran the frames up to 1.7 times
## slow (3.5 times under the lab's screenshots). The real time since the last poll, scaled as the timer is.
var _anim_last_ms := 0

var _anim_frames: Array[Image] = []
var _anim_delays: Array[int] = []
var _anim_i := 0
## The frame the animation goes back to after the last (Pools' loop frame; 0 in the other games).
var _anim_loop := 0
var _anim_timer: Timer
## Main chat 163 (Talonius' Pool v1.3: eclmenu.pas DisplayPortrait / DisplayMonster, eclvm.pas EclPicture and the walking
## loop; DOSBox at 5:7's audience hall from check 5's start): a menu turns an event's picture only while this is set
## (with the picture up). Drawing a head-and-body portrait clears it; a step sets it (after the square's on-move entry,
## before its event), and so does PICTURE 255 taking a picture down. So after the guards' portrait (TWO GUARDS MOVE TO
## BAR YOUR PATH) and their fight, the dragon's picture holds its first frame at PRESS BUTTON OR RETURN TO CONTINUE;
## with the guards dead before (no portrait) it turns. Ours turned it both times. False at the start, as the original's.
var _pic_drawn := false


## Curse's tinted picture (EclVM.anim_request_cell; Talonius' Curse portrait.pas DisplayImageBuf and blit.pas RemapPic,
## read only): each pass sends a quarter of the pixels of every tinted colour to light red (black, blue, green, cyan,
## dark grey, light blue, light cyan, light magenta and white; red, magenta, brown, light grey, light green and yellow
## stay), one pass as the picture is drawn and one each pass of a horizontal menu's wait until the menu clears the
## request. DOSBox (main chat 195, the Wizard's Tower, lab data/c195/ck46 c1-c6, d1-d8): the bond fades to the light
## red field in 2-3 s and stays so (the last stray pixels are random in both). The original's passes draw on its own
## Random (a count that follows the player's wait): ours draws on the display's.
const TINT_TO := [12, 12, 12, 12, 4, 5, 6, 7, 12, 12, 10, 12, 12, 12, 14, 12]
const TINT_PASS := 0.13     # a pass about every 0.13 s once the menu waits (DOSBox: 2602 pixels to 29 in 2.5 s)
var _tint_timer: Timer
var _tint_rng := RandomNumberGenerator.new()


func _start_tint() -> void:
	_event_image = _event_image.duplicate()
	_event_image.convert(Image.FORMAT_RGB8)
	_tint_pass_once()
	if _tint_timer == null:
		_tint_timer = Timer.new()
		_tint_timer.one_shot = true
		_tint_timer.timeout.connect(_tint_tick)
		add_child(_tint_timer)
	_tint_timer.start(TINT_PASS)


func _tint_tick() -> void:
	var cell := EclVM.anim_request_cell()
	if _event_image == null or cell < 0 or _vm.read_var(cell) == 0:
		return
	if _vm.state == EclVM.State.MENU and not _vm.menu_vertical:
		_tint_pass_once()
		_show()
	_tint_timer.start(TINT_PASS)


func _tint_pass_once() -> void:
	var pal := EgaPicture.PALETTE_RGB
	var index := {}
	for i in 16:
		index[Color8(pal[i * 3], pal[i * 3 + 1], pal[i * 3 + 2])] = i
	var to_c: Array[Color] = []
	for i in 16:
		var t: int = TINT_TO[i]
		to_c.append(Color8(pal[t * 3], pal[t * 3 + 1], pal[t * 3 + 2]))
	for y in _event_image.get_height():
		for x in _event_image.get_width():
			var c := _event_image.get_pixel(x, y)
			var i: int = index.get(Color8(c.r8, c.g8, c.b8), -1)
			if i >= 0 and TINT_TO[i] != i and _tint_rng.randi() % 4 == 0:
				_event_image.set_pixel(x, y, to_c[i])


func _start_picture_animation(id: int) -> void:
	_anim_frames = []
	_anim_delays = []
	_anim_i = 0
	_anim_loop = 0
	_pic_parts = {}
	_pic_preset = []
	if Engine.time_scale > 1.0:
		return        # the lab's fast runs: no animation
	var order := [_vm_file]
	for n in range(1, 9):
		if n != _vm_file:
			order.append(n)
	for n in order:
		var name := "PIC%d.DAX" % n
		if not _dax_cache.has(name):
			_dax_cache[name] = DaxFile.open(_game_path.path_join(name))
		var dax: DaxFile = _dax_cache[name]
		if dax != null and dax.blocks.has(id) and EgaPicture.vga_game():
			# Pools (main chat 307; Talonius' Pools portrait.pas LoadAnimation and menucore.pas MenuHorizontal, read
			# only): the VGA block's frames whole; after the last the menu goes back to the block's loop frame, and a
			# frame whose delay is 99 stands (_next_picture_frame). The delays' unit is Pool's (tenths of a second).
			var v := EgaPicture.decode_vga_anim(dax.blocks[id])
			if v == null:
				return
			# Main chat 307 (*seen*: pdlab from p163b_phlan_camp at the temple of Sune, 2,1 N, PIC 149 at YES NO:
			# its two ranges turned every 0.11 and 0.22 s, data/c307/pd307/temple_p163b_phlan_camp, cyc/anpic.py):
			# a PIC with a palette preset (EgaPicture.cycle_preset) turns it in the menus as the overland's picture.
			var preset := EgaPicture.cycle_preset(_game_path, id) if GameData.game().has("palette_cycling") else []
			var moves := v.frames.size() >= 2 and CampScreen.pictures_animate()
			if not moves and preset.is_empty():
				return
			if moves:
				_anim_frames = v.frames
			else:
				_anim_frames.append(v.frames[0])
			_anim_delays = v.delays
			_anim_loop = clampi(v.loop_first, 0, v.frames.size() - 1)
			if not preset.is_empty():
				_pic_parts = EgaPicture.vga_anim_parts(dax.blocks[id])
				_pic_preset = preset
				_pic_steps = []
				_pic_last = []
				for r in preset:
					_pic_steps.append(0)
					_pic_last.append(Time.get_ticks_msec())
				_pic_menu_key = ""
			break
		if dax != null and dax.blocks.has(id):
			var pic := EgaPicture.decode_animated(dax.blocks[id])
			if pic == null or pic.frames.size() < 2:
				return
			if not CampScreen.pictures_animate():
				return        # Curse's ANIMATION OFF: the first frame only (Talonius' Curse portrait.pas, read only)
			_anim_frames = EgaPicture.xor_frames(dax.blocks[id])
			_anim_delays = pic.delays
			break
	if _anim_frames.size() < 2 and _pic_preset.is_empty():
		return
	if _anim_timer == null:
		_anim_timer = Timer.new()
		_anim_timer.one_shot = true
		_anim_timer.timeout.connect(_next_picture_frame)
		add_child(_anim_timer)
	_anim_elapsed = 0.0
	_anim_last_ms = Time.get_ticks_msec()
	_anim_timer.start(ANIM_POLL)


## A frame's time: its delay in tenths of a second (the menu waits until delay x 10 hundredths have passed, 0x2CDB3),
## read off the 18.2 Hz BIOS clock, so rounded up to its ticks: delays 2, 4, 6 stood 0.22, 0.45, 0.6 s in DOSBox.
func _frame_seconds(i: int) -> float:
	var d: int = maxi(_anim_delays[i] if i < _anim_delays.size() else 2, 1)
	return ceilf(d * 0.1 / BIOS_TICK - 0.001) * BIOS_TICK


func _next_picture_frame() -> void:
	if (_anim_frames.size() < 2 and _pic_preset.is_empty()) or not _event_image in _anim_frames:
		_anim_frames = []
		_pic_preset = []
		return
	_anim_timer.start(ANIM_POLL)
	if not _pic_preset.is_empty() and _pic_cycle_tick():
		# Pools: the palette turned; the frame on show drawn again with it (kept in _anim_frames, so it stays "ours").
		var img := EgaPicture.anim_frame(_pic_parts, _anim_i, _pic_preset, _pic_steps)
		_anim_frames[_anim_i] = img
		_event_image = img
		_show()
	if _anim_frames.size() < 2:
		return
	var now_ms := Time.get_ticks_msec()
	var polled := maxf(ANIM_POLL, (now_ms - _anim_last_ms) / 1000.0 * Engine.time_scale)
	_anim_last_ms = now_ms
	if not _picture_menu_animates():
		_anim_elapsed = 0.0
		return
	_anim_elapsed += polled
	var stood := _frame_seconds(_anim_i)
	if _anim_elapsed + 0.001 < stood:
		return
	if EgaPicture.vga_game() and _anim_i < _anim_delays.size() and _anim_delays[_anim_i] == 99:
		return        # Pools: a frame with delay 99 stands (menucore.pas MenuHorizontal, read only)
	# The original turns on the tick itself (it polls without pause): the time past it counts for the next frame.
	_anim_elapsed = _anim_elapsed - stood if _anim_elapsed < 2.0 * stood else 0.0
	_anim_i += 1
	if _anim_i >= _anim_frames.size():
		_anim_i = _anim_loop
	if not _pic_preset.is_empty():
		_anim_frames[_anim_i] = EgaPicture.anim_frame(_pic_parts, _anim_i, _pic_preset, _pic_steps)
	_event_image = _anim_frames[_anim_i]
	_show()


## Pools' PIC palette cycling (main chat 307): the block's parts, its preset, each range's turns and last turn, and the
## menu they count in (a new menu restarts the counts, as MenuHorizontal's animTicks).
var _pic_parts: Dictionary = {}
var _pic_preset: Array = []
var _pic_steps: Array = []
var _pic_last: Array = []
var _pic_menu_key := ""


## Moves the PIC's turns on while a menu waits (any horizontal menu, the walking menu too); true when a range turned.
func _pic_cycle_tick() -> bool:
	var now := Time.get_ticks_msec()
	var waiting := (_vm.state == EclVM.State.MENU and not _vm.menu_vertical) \
			or (_vm.state in [EclVM.State.IDLE, EclVM.State.DONE] and not _busy)
	var key := "%d|%d|%s" % [_vm.state, _vm.pc, str(_vm.menu)] if waiting else ""
	if key != _pic_menu_key:
		_pic_menu_key = key
		for k in _pic_last.size():
			_pic_last[k] = now
		return false
	if not waiting:
		return false
	var mult := int(GameData.game().get("palette_cycling", {}).get("delay_mult", 1))
	var turned := false
	for k in _pic_preset.size():
		var period := roundi((int(_pic_preset[k][2]) * mult * 100 / 549 + 1) * 54.925)
		if now - int(_pic_last[k]) >= period:
			_pic_steps[k] = int(_pic_steps[k]) + 1
			_pic_last[k] = int(_pic_last[k]) + period if now - int(_pic_last[k]) < 2 * period else now
			turned = true
	return turned


## The script waits at a menu that turns a picture's frames: MENU_HORIZONTAL (PRESS <RETURN> too) or ENCOUNTER_MENU.
func _picture_menu_animates() -> bool:
	# Pools (game.json menus press_animates; main chat 307, Talonius' Pools eclvm.pas EclContinuePrompt and
	# EclJournalEntry, read only: the PRESS prompt is MenuHorizontalCharacterSelect with the picture's animate flag).
	var menus: Dictionary = GameData.game().get("menus", {})
	var kinds := ["", "encounter", "press"] if bool(menus.get("press_animates", false)) else ["", "encounter"]
	# Pools (game.json menus yes_no_animates; main chat 331, *seen*: pdlab, Moander's priestess's DO YOU SAVE HER?,
	# PIC 43's second frame two seconds in, g331 qpy k02-k03; Talonius' Pools menucore.pas YesNoMenu passes
	# eclPicShown as the animate flag, read only): a script's YES NO turns the picture's frames too.
	if bool(menus.get("yes_no_animates", false)):
		kinds.append("yes_no")
	return _vm != null and _vm.state == EclVM.State.MENU and not _vm.menu_vertical and _vm._menu_kind in kinds \
			and not _vm.menu.is_empty() and _pic_drawn


## First frame of picture block `id` from PREFIX<n>.DAX, preferring the current script's file.
func _find_picture(prefix: String, id: int) -> Image:
	var first := _pic_disk(id) if prefix == "PIC" else _vm_file
	var order := [first]
	for n in range(1, 9):
		if n != first:
			order.append(n)
	for n in order:
		var name := "%s%d.DAX" % [prefix, n]
		if not _dax_cache.has(name):
			# A file the game hasn't (Curse has no BODY1.DAX) is skipped without DaxFile's error (main chat 181).
			var p := _game_path.path_join(name)
			_dax_cache[name] = DaxFile.open(p) if GameData.exists(p) else null
		var dax: DaxFile = _dax_cache[name]
		if dax != null and dax.blocks.has(id):
			var pic := EgaPicture.decode_any(dax.blocks[id])
			if pic != null and not pic.frames.is_empty():
				return pic.frames[0]
	return null


## The area's LOAD_AREA_DECO operands, from its event script: the ECL block with the
## map's id in the same-numbered file, else any block there that loads the map, else the
## first wall setting in that file.
func _area_deco(file_no: int, area_id: int) -> Array:
	var ecl := DaxFile.open(_game_path.path_join("ECL%d.DAX" % file_no))
	if ecl == null:
		return []
	if ecl.blocks.has(area_id):
		var own := _script(file_no, area_id, ecl)
		var deco := own.wall_ids_for_map(area_id)
		if not deco.is_empty():
			return deco
	for id in ecl.ids():
		var other := _script(file_no, id, ecl)
		if other.loads_map(area_id):
			var deco := other.wall_ids_for_map(area_id)
			if not deco.is_empty():
				return deco
	for id in ecl.ids():
		var deco := _script(file_no, id, ecl).wall_ids_for_map(-1)
		if not deco.is_empty():
			return deco
	return []


var _scripts := {}   # "file:id" -> EclScript
var _walls_set := -1  # Death Knights: the wall set _walls was built from


func _script(file_no: int, id: int, ecl: DaxFile = null) -> EclScript:
	var key := "%d:%d" % [file_no, id]
	if not _scripts.has(key):
		if ecl == null:
			ecl = DaxFile.open(_game_path.path_join("ECL%d.DAX" % file_no))
		if ecl == null:
			push_warning("no ECL%d.DAX for script %s" % [file_no, key])   # chat 18: was a crash
			return null
		_scripts[key] = EclScript.decode(ecl.blocks.get(id, PackedByteArray()))
	return _scripts[key]


func _layout() -> void:
	# Walk mode: view on the left, map on the right. Otherwise one panel fills the screen.
	var walk := _mode == Mode.WALK
	_picture.anchor_right = 0.5 if walk else 1.0
	_map_view.anchor_left = 0.5 if walk else 0.0
	_picture.visible = _mode != Mode.MAPS
	_map_view.visible = _mode != Mode.PICTURES
	_message.visible = walk
	var original := walk and not _dev_view
	_screen.visible = original
	if original:
		_picture.visible = false
		_map_view.visible = false
		_message.visible = false
		_status.visible = false
	else:
		_status.visible = true
	# Leave room under the view for event text.
	_picture.offset_bottom = -236.0 if walk else -60.0
	if not walk:
		_map_view.set_marker(Vector2i(-1, -1), 0)


## P178's SETTINGS in the game, with the Conveniences (Esc or K on the walking screen). Closing it redraws, and
## LEVEL UP ANYWHERE looks at once if it was just turned on.
func _open_settings() -> void:
	if _settings_screen == null:
		_settings_screen = GameSettings.new()
		# P198 (main chat 253): every SETTINGS entry is here now; the automap's switch is read as a game starts, so read
		# it again on the way back (the others are read where they're used).
		_settings_screen.closed.connect(func() -> void:
			_automap.enabled = Automap.load_enabled()
			_automap.queue_redraw()
			_show())
		add_child(_settings_screen)
	_settings_screen.open()


func _show() -> void:
	if not GameScreen.read_cell.is_valid():
		GameScreen.read_cell = func(a: int) -> int: return _vm.read_byte(a)   # Champions' moons (main chat 269)
		CurseOverland.read_cell = GameScreen.read_cell   # Pools' area picture by tile set (main chat 306)
		_moons_from(PackedByteArray())
	_layout()
	if _mode == Mode.WALK and Conveniences.anywhere():
		_maybe_level_up.call_deferred()
	if _mode == Mode.PICTURES:
		if _pictures.is_empty():
			_status.text = "No pictures decoded."
			return
		var e: Dictionary = _pictures[_pic_index]
		var pic: EgaPicture = e.pic
		_picture.texture = ImageTexture.create_from_image(pic.sheet())
		_status.text = "PICTURES  %s block %d   %dx%d   %d frame(s)   [%d/%d]\n←/→ picture   ↑/↓ file   Tab maps" % [
			e.file, e.id, pic.width, pic.height, pic.frames.size(), _pic_index + 1, _pictures.size()]
		return
	if _maps.is_empty():
		_status.text = "No maps decoded."
		return
	var e: Dictionary = _maps[_map_index]
	_map_view.map = e.map
	var area: String = _area_name(e)
	if _mode == Mode.MAPS:
		var hint: String = _area_text.get(e.id, "")
		if hint.length() > 70:
			hint = hint.substr(0, 70) + "..."
		_status.text = "MAPS  %s — %s block %d  [%d/%d]   %s\nwalls coloured by type, doors gold, shaded = flag bit 7 (unknown)    ←/→ map   Enter walk   Tab walk" % [
			area, e.file, e.id, _map_index + 1, _maps.size(), hint]
		return
	# Walk mode
	if dev_no_draw:
		# Chat 17: the lab's headless runs (--no-draw) skip the drawing: about 9 ms a call, a
		# third of a coverage run's time. Only what the game needs from here is done.
		if not _vm.on_overland and not _off_3d():
			_ensure_area_script()
			# The automap's visited squares still count (chat 37): the bot's checkpoints are quick
			# saves, and a checkpoint loaded for play or a recording should carry the map.
			_automap_place(e)
		return
	if _vm.on_overland and _vm.overland != null:
		_view_img = _event_image if _event_image != null else _overland_view()
		_picture.texture = ImageTexture.create_from_image(_view_img)
		_status.text = "WILDERNESS  %s   ECL%d block %d\n←↑→↓ move   E encamp  S search  L look  V view  F2 save  F3 load" % [
			_overland_place(), _vm_file, _vm_block]
		if _screen.visible:
			_draw_screen()
		return
	if GameData.game().has("wall_sets") and (_walls_for != _map_index or _walls_set != _vm.wall_set):
		# Death Knights (Combat Chat 210): one loaded wall set of 15 walls, not three LOAD_AREA_DECO slots.
		_walls = WallSet.build_set(_game_path, _vm.wall_set)
		_walls_for = _map_index
		_walls_set = _vm.wall_set
		if _walls != null and _walls.palette.size() == 768:
			# Pools (main chat 306): the view's 256 colours, EGA's 16 under the wall set's own slots.
			var pal := PackedByteArray(EgaPicture.PALETTE_RGB)
			pal.resize(768)
			for i in range(48, 768):
				pal[i] = _walls.palette[i]
			DungeonView.vga_palette = pal
	if _walls_for != _map_index:
		var file_no := int(String(e.file).trim_prefix("GEO").trim_suffix(".DAX"))
		_deco = _area_deco(file_no, e.id)
		# Main chat 194 (DOSBox, check 714): Curse's Hap (ECL5.49) and the Cave of the Dracolich (ECL5.50) share GEO5's
		# map 50 with their own walls (12; the Cave's 8 and 14): the walls are the running script's LOAD_AREA_DECO, not
		# the first script found for the map (ours drew the Cave's red trees in Hap's streets).
		if GameData.game().get("deco_from_script", false) and _vm.area_deco.size() == 3 \
				and not _vm.area_map.is_empty() and int(_vm.area_map[0]) == int(e.id):
			_deco = _vm.area_deco.duplicate()
		elif GameData.game().get("deco_from_script", false) and _vm.area_deco.is_empty() and _load_deco:
			var own := _script(_vm_file, _vm_block)
			if own != null and own.loads_map(int(e.id)):
				var ids := own.wall_ids_for_map(int(e.id))
				if ids.size() == 3:
					_deco = ids
			elif own != null and not own.loads_any_map():
				# Main chat 204 (DOSBox, check 810: the Player's save in the Shrine, ECL4.33 on 4.32's map): a script that
				# loads no map of its own draws with its own LOAD_AREA_DECO (4.33's 3, 10, 11: the altar room's wooden
				# walls); ours took the map's owner's (4.32's stone).
				var ids := own.wall_ids_for_map(-1)
				if ids.size() == 3:
					_deco = ids
		_walls = WallSet.build_for_area(_game_path, file_no, _deco)
		_walls_for = _map_index
	var kov_3d_bare := _walls_bare_3d()
	if (_walls == null or _walls.walls.is_empty()) and (_off_3d() or kov_3d_bare) and _screen.visible:
		# Pools' area map (main chat 306): no wall set loaded there (the save's 0), the screen is the area picture.
		# Main chat 340 (*seen*: pdlab, g340 ma1 k06-k14 against ours' o_ma1, Melvaunt's army from p225_realm at 20,5,
		# [003B] 1 and [00E0] 0): ECL1.17 0x9653 turns the map pane off and the 3D view on with no map loaded (0x84DD,
		# before PICTURE 113, Priam): the original draws the walking screen's frame, the party list and Priam in the view,
		# the pages typing below; ours drew nothing ("no wall graphics") until the map came back. The view is the
		# script's picture, else black.
		if kov_3d_bare and _event_image != null:
			_view_img = _event_image
		elif _view_img == null or kov_3d_bare:
			_view_img = Image.create(DungeonView.SIZE, DungeonView.SIZE, false, Image.FORMAT_RGB8)
		_draw_screen()
		return
	if _walls == null or _walls.walls.is_empty():
		_status.text = "WALK  %s — no wall graphics found" % area
		return
	_rider_away = true      # chat 120: a 3D screen: the wilderness's view is drawn anew on the way back
	_ensure_area_script()
	e = _maps[_map_index]
	# Chat 120 (GAME.OVR 0x2DD1A): the sky is DS:0x0C26's colour for the area's sky cell: 0x49FE on a square whose
	# info byte has bit 7 (indoors: 8:13's caves, New Phlan's buildings), 0x49FD elsewhere. The cell isn't the colour
	# itself (DOSBox, New Phlan at 20:56 with 0x49FD = 8: a black sky; ours drew dark grey; 8:13 with 0x49FE = 8:
	# black, ours cyan).
	# Main chat 237 (DOSBox, check 1102's frame 2): a square still on screen after a script's move (_stale_view) keeps
	# its own sky (the street's, not the guild square's indoors).
	var sky_at := _pos
	if not _stale_view.is_empty() and not _stale_view_done and _stale_at == [_pos, _facing, _map_index]:
		sky_at = _stale_view[0]
	var sky_cell := EclVM.SKY_INDOORS if e.map.flag(sky_at.x, sky_at.y) & 0x80 else EclVM.SKY_OUTDOORS
	var sky_code := _vm.read_byte(sky_cell)
	if _vm.place_drawn.has("sky") and _vm.place_drawn["at"] == [_pos.x, _pos.y, _facing]:
		# Chat 121: the sky as CALL 0x2C90 drew it, until the next redraw (see EclVM.place_drawn).
		sky_code = int(_vm.place_drawn["sky"][1 if sky_cell == EclVM.SKY_INDOORS else 0])
	_dungeon.sky_color = _sky_colours()[sky_code & 15]
	# Chat 121 (GAME.OVR 0x2ED72): the view reads off-map squares at the map's other edge but in blocks 0 and 10.
	# Death Knights: 0 and 80 (game.json view_unwrapped_blocks; Combat 233, DOSBox Cerberus ECL3.80: 11,2 E and 13,1 W
	# show no far wall past the north edge, f/q17, f/r2; Talonius' Pools and Silver view3d.pas GetWallType, read only).
	# Combat 237: the loaded script's block, not the map's (Talonius' Pool MapSquare and Pools GetWallType test the
	# ECL script id, read only; DOSBox Death Knights' Dulcimer, ECL3.81 on Cerberus' map 80, 2,13 N: the far row's
	# filler at view x 0-7 from the wrapped 15,11, combat236 f/b126 and combat237 f/j126). Map id only before a script.
	_dungeon.wrap = true
	var script_block: int = _vm_block if _vm_block >= 0 else int(e.id)
	for b in GameData.game().get("view_unwrapped_blocks", [0, 10]):
		if int(b) == script_block:
			_dungeon.wrap = false
	_dungeon.set_backdrop(_vm.backdrop_ground, _vm.backdrop_line)
	_dungeon.sky_pics = DungeonView.load_sky(_game_path)    # Curse's backdrop pictures (main chat 192)
	_dungeon.back_pics = DungeonView.load_back(_game_path, _vm.wall_set, GameScreen.read_cell)    # Death Knights' (Combat Chat 210)
	_dungeon.hour = GameClock.hour(_vm)
	if _vm.view_blank:
		# After a rune page, an empty view until the party turns or steps (EclVM.view_blank; DOSBox, main chat 109).
		var here := [_pos, _facing, _map_index]
		if _blank_at.is_empty():
			_blank_at = here
		elif _blank_at != here:
			_vm.view_blank = false
			_blank_at = []
	elif not _blank_at.is_empty():
		_blank_at = []
	var vpos := _pos
	var vface := _facing
	if not _stale_view.is_empty():
		if _stale_at != [_pos, _facing, _map_index]:
			_stale_view = []
		elif not _stale_view_done:
			vpos = _stale_view[0]
			vface = _stale_view[1]
	if _arrival_held != null and (_vm.redraw_calls != _arrival_calls
			or not (_vm.running_entry == 4 and _vm.state in [EclVM.State.MENU, EclVM.State.WAIT, EclVM.State.INPUT])):
		_arrival_held = null
	if _arrival_held != null:
		_view_img = _arrival_held
		_picture.texture = ImageTexture.create_from_image(_view_img)
	elif _vm.view_blank and _event_image == null:
		var v := DungeonView.to_image(_dungeon.render(e.map, _walls, _pos.x, _pos.y, _facing))
		_view_img = Image.create(v.get_width(), v.get_height(), false, Image.FORMAT_RGBA8)
		_view_img.fill(Color.BLACK)
		_picture.texture = ImageTexture.create_from_image(_view_img)
	elif _event_image != null:
		_view_img = _event_image
		_picture.texture = ImageTexture.create_from_image(_view_img)
	else:
		var view := _dungeon.render(e.map, _walls, vpos.x, vpos.y, vface)
		var view_pal := PackedByteArray()
		if _vm.sprite_id >= 0 and not _vm.sprite_hidden and CampScreen.monsters_shown():
			var frames := _sprite_frames(_vm.sprite_id)
			if not frames.is_empty():
				# A figure can't stand beyond a wall right in front of you.
				var distance := _vm.sprite_distance
				var map0: GeoMap = e.map
				var ahead := _pos + DungeonView.DELTA[_facing]
				if map0.wall(_pos.x, _pos.y, _facing) > 0:
					distance = 0
				elif distance > 1 and ahead.x >= 0 and ahead.y >= 0 and ahead.x < GeoMap.SIZE \
						and ahead.y < GeoMap.SIZE and map0.wall(ahead.x, ahead.y, _facing) > 0:
					distance = 1
				DungeonView.draw_sprite(view, frames[mini(distance, frames.size() - 1)])
				view_pal = DungeonView.sprite_palette(frames[mini(distance, frames.size() - 1)])
		_view_img = DungeonView.to_image(view, view_pal)
		_picture.texture = ImageTexture.create_from_image(_view_img)
	_map_view.set_marker(_pos, _facing)
	# P118 (Combat Chat 67): the view's pictures when it was drawn from here, for the automap's door marks.
	var drawn_walls: WallSet = _walls if _event_image == null and not _vm.view_blank and (_stale_view.is_empty() or _stale_view_done) else null
	if not _off_3d():      # Curse's overland and villages: no area map is up (main chat 191)
		_automap_place(e, drawn_walls)
	var facing_name: String = ["North", "East", "South", "West"][_facing]
	var map: GeoMap = e.map
	var night := GameClock.hour(_vm) >= 14
	var script_name := "ECL%d block %d" % [_vm_file, _vm_block] if _vm.ecl != null else "no script"
	_status.text = "WALK  %s   %d,%d facing %s  %s   event %d   %s   %s\n↑ forward  ↓ back  ←/→ turn   E encamp  S search  L look  V view  F2 save  F3 load   N day/night  O outlines  C capture  G go to  F4 script   Tab pictures" % [
		area, _pos.x, _pos.y, facing_name, GameClock.text(_vm), map.flag(_pos.x, _pos.y) & 127,
		("night" if night else "day") + ("  SEARCH" if _searching else ""), script_name]
	if _screen.visible:
		_draw_screen()


## The adventure screen as the original shows it.
## The walking menu's words' letters (chat 122: the wilderness's menu has no AREA).
func _walk_words() -> Array:
	var letters: Array = []
	for w in _walk_menu_words():
		letters.append(String(w).left(1))
	return letters


## The walking menu's words. Silver Blades (game.json move_mode; main chat 254, the Lead's ruling 2026-12-12 18:35: match
## the original; Talonius' Silver Blades explore.pas MapMainMenu, read only): MOVE AREA CAST VIEW ENCAMP SEARCH LOOK, and
## in move mode (after MOVE) only EXIT.
func _walk_menu_words() -> Array:
	if _kov():
		return ["EXIT"] if _move_mode else ["MOVE", "ENCAMP"]
	if _move_game():
		return ["EXIT"] if _move_mode else ["MOVE", "AREA", "CAST", "VIEW", "ENCAMP", "SEARCH", "LOOK"]
	return ["CAST", "VIEW", "ENCAMP", "SEARCH", "LOOK"] if _vm.on_overland else ["AREA", "CAST", "VIEW", "ENCAMP", "SEARCH", "LOOK"]


## Champions' overland walk (main chat 269; game.json overland_walk; DOSBox, the Champions lab from the Player's p351 save
## D: LEAVE, NO, then MOVE): while the overland's flag cell isn't 0 and the 3D view is off, the walking menu is MOVE
## ENCAMP and MOVE's is EXIT (as Silver Blades' move mode); each arrow moves the party's cell on the map of the lands one
## square that way (no facing): the block's on-move (entry 0) runs first, on the square the party stands on with the
## step's heading in `heading` (0 N, 2 E, 4 S, 6 W: ECL1.16's water tables by square and heading); a refusal (255 in
## 0x6DC9: YOU QUICKLY TIRE OF SWIMMING AND RETURN TO SHORE.) leaves the party there with no time passed, else it moves
## and 12 hours pass (one step: 22:03 to 10:03 the next day; four steps 48 hours, nine 108; the swimming step none);
## then the square's event (entry 1: the places' YOU ARE NEAR ... DO YOU ENTER?, the wild's encounters), refused or not
## (DOSBox: after the swimming line, YOU HAVE DISCOVERED SOME HOSTILE CREATURES.).
func _kov_cfg() -> Dictionary:
	return GameData.game().get("overland_walk", {})


func _kov() -> bool:
	var c := _kov_cfg()
	if c.is_empty() or _vm == null or _vm.ecl == null or _camp.visible or _combat.visible:
		return false
	return _vm.read_byte(String(c.get("flag", "0")).hex_to_int()) != 0 and _vm.mem[EclVM.VIEW_3D] == 0


## Whether the map of the lands is the view, a camp over it too (Combat 223: Death Knights' save from the map keeps the
## last 3D square and its byte as loaded and writes the state before the camp 3; the original's slot H: 6,15 S, 150, 3).
func _kov_map_up() -> bool:
	var c := _kov_cfg()
	if c.is_empty() or _vm == null or _vm.ecl == null:
		return false
	return _vm.read_byte(String(c.get("flag", "0")).hex_to_int()) != 0 and _vm.mem[EclVM.VIEW_3D] == 0


## The map of the lands' eight headings, 0 north to 7 north-west (Talonius' Pools explore.pas, read only).
const KOV_DELTA: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1),
		Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
## Pools (game.json overland_walk diagonals): Home, PgUp, PgDn and End head the four diagonals (keypad 7, 9, 3, 1).
const KOV_DIAGONAL_KEYS := {KEY_HOME: 7, KEY_PAGEUP: 1, KEY_PAGEDOWN: 3, KEY_END: 5, KEY_KP_7: 7, KEY_KP_9: 1,
		KEY_KP_3: 3, KEY_KP_1: 5}


## One step on the map of the lands at heading h (0-7: 0 north, 2 east, 4 south, 6 west).
## Pools (main chat 305; game.json overland_walk, Talonius' Pools explore.pas MapMainMenu, MovePartyWilderness and
## eclvm.pas GameLoop, read only): the heading is the party's raw facing (bank 0's 0x23, which ECL1.17's on-move reads
## through ON_GOSUB for its eight tables, and writes 255 to 0x03 to refuse); `edge_clamps`: a step past the 38 by 15
## window keeps the edge's cell and still takes the 12 hours (newCol / newRow clamped), where Champions' refuses it.
func _kov_step(h: int) -> void:
	var c := _kov_cfg()
	var from := Vector2i(_vm.read_byte(String(c.get("x", "0")).hex_to_int()), _vm.read_byte(String(c.get("y", "0")).hex_to_int()))
	var to := from + KOV_DELTA[h & 7]
	var mx := int(c.get("max_x", 37))
	var my := int(c.get("max_y", 14))
	if to.x < 0 or to.y < 0 or to.x > mx or to.y > my:
		if not bool(c.get("edge_clamps", false)):
			return
		to = Vector2i(clampi(to.x, 0, mx), clampi(to.y, 0, my))
	_vm.write_byte(String(c.get("heading", "0")).hex_to_int(), h & 7)
	if bool(c.get("heading_is_facing", false)) and h % 2 == 0:
		_facing = (h / 2) as DungeonView.Dir     # the map's arrow turns the party (heading_is_facing)
	elif bool(c.get("arrow_turns", false)) and h % 2 == 0:
		# Main chat 330 (Combat 255's request; DOSBox combat255 pd/w1, pd/w2: on Pools' area map Left turned the facing
		# 2 to 3, Right to 1; Talonius' Pools explore.pas MapMainMenu, read only: each arrow sets mapState.facing). The
		# heading cell already holds the raw facing (Esc's step reads it); the party's turns too, so the place line and
		# an outdoor fight's placement follow it. Ours kept the facing the party had come in with. The diagonals' odd
		# facings have no 4-way equal in ours: they leave it (not yet seen in the original).
		_facing = (h / 2) as DungeonView.Dir
		_vm.write_byte(EclVM.PARTY_DIR, h / 2)
	_vm.write_byte(EclVM.MOVEMENT_BLOCK, 0)
	_message.text = ""
	_kov_from = to
	_vm.clear_output()
	_vm.walk_menu_next = true
	_vm.start(0)
	_after_vm()


func _kov_moved() -> void:
	var c := _kov_cfg()
	var to := _kov_from
	_kov_from = Vector2i(-1, -1)
	if _vm.read_byte(EclVM.MOVEMENT_BLOCK) != 255:
		_vm.write_byte(String(c.get("x", "0")).hex_to_int(), to.x)
		_vm.write_byte(String(c.get("y", "0")).hex_to_int(), to.y)
		_pass_time(GameClock.HOUR, int(c.get("hours", 12)))
	var keep := _vm.text
	_vm.walk_menu_next = true
	_vm.start(1)
	if _vm.text == "" and not _vm.text_changed:
		_vm.text = keep
	_after_vm()


func _move_game() -> bool:
	return bool(GameData.game().get("move_mode", false))


## Combat 223 (rule exit_keeps_list; DOSBox lab combat221 f/g34, g40-g42, g50: after ECL2.49's DAMAGE on DURFEY and the
## script's EXIT, MOVE, Left, Right and Esc keep DURFEY lit; VIEW (g51) is SIR LOIN's; Talonius' Pools and Silver Blades
## explore.pas MapMainMenu, read only: MOVE only clears the bottom line, and leaving move mode or turning draws no list).
## In a move-mode game MOVE and every key in move mode leave the list as the script left it.
func _move_key_keeps_list(event: InputEventKey, key: int) -> bool:
	if event == null or not _move_game():
		return false
	if _move_mode:
		# Move mode takes only the arrows, Esc and EXIT; the other keys do nothing there (ours' M is the QoL mini-map).
		return not (event.ctrl_pressed or event.alt_pressed or (key >= KEY_F1 and key <= KEY_F12))
	if key == KEY_M and not event.alt_pressed and not event.shift_pressed:
		return true
	if event.is_action("ui_accept") and key != KEY_SPACE:
		var words := _walk_words()
		var hl := EclVM.menu_lit(words.size())
		return hl >= 0 and hl < words.size() and String(words[hl]) == "MOVE"
	return false


## Silver Blades' walking menu keys (main chat 254; Talonius' Silver Blades explore.pas MapMainMenu, menucore.pas
## MenuHorizontal and viewchar.pas SelectPrevNextChar, read only). True when the key is taken here; false lets the
## walking screen's own handling go on (in move mode the arrows' steps and turns; ours' own keys in both).
## The menu: Left / Right move the lit word (the menu routine keeps them for a menu of more than one word), Up the
## member above (from the first, the last), Down the one below (from the last, the first), any other extended key the
## first member; M enters move mode. ',' and '.' are no keys (Pool's and Curse's move the lit word).
## Move mode (EXIT only): Up a step, Down turn round, Left / Right turn; E (or Enter, its lit word) leaves; other letters
## and extended keys do nothing. M there is ours' mini-map (QoL: no key in the original's move mode).
## Pools (main chat 307; EclVM.colour_runs): each PRINT's own colour by row and column of the wrapped box. The rows'
## letters are the text's in order (the wrap only drops spaces and line breaks), so each is matched to its offset.
func _message_runs(lines: PackedStringArray, shown: String, lead: int, runs: Array) -> Array:
	var out: Array = []
	if runs.is_empty():
		return out
	var t := 0
	for line in lines:
		var row: Array = []
		var last := -2
		for col in line.length():
			while t < shown.length() and shown[t] != line[col]:
				t += 1
			var c := EclVM.colour_at(runs, t + lead)
			if c != last:
				row.append([col, c])
				last = c
			t += 1
		out.append(row)
	return out


func _move_menu_key(event: InputEventKey, key: int) -> bool:
	if _move_mode:
		if key == KEY_E or (key == KEY_ESCAPE and bool(GameData.game().get("move_escape_leaves", false))):
			# Combat 217: Death Knights (game.json move_escape_leaves; DOSBox lab combat217 f/n0, f/t0: Esc in move
			# mode gave MOVE AREA CAST VIEW ENCAMP SEARCH LOOK twice; Pools' explore.pas MapMainMenu, read only:
			# "until Exit or Escape returns to the menu"). Silver's MenuHorizontal makes Esc no key, so it stays.
			_move_mode = false
			if key == KEY_ESCAPE and _kov():
				# Combat 221 (DOSBox lab combat221 f/p50, p60: the map of the lands after NO to YOU ARE AT THE HIGH CLERISTS
				# TOWER. DO YOU ENTER?, Esc: MOVE ENCAMP over an empty box; Pools explore.pas MapMainMenu, read only: Esc
				# ends the map's menu loop, whose end clears the text box). Ours kept the question.
				_vm.text = ""
				_vm.text_changed = true
				_message.text = ""
				var kc := _kov_cfg()
				if bool(kc.get("escape_steps", false)) and _kov_from.x < 0:
					# Combat 222 (DOSBox lab combat222: in move mode heading north at 6,6, Esc: MOVE ENCAMP and the party at
					# 6,5, f/e0, e1; a second look, combat221 f/p50, p60: after the tunnel, heading south, the mark a row
					# down; Talonius' Pools explore.pas MapMainMenu and ResolveMovement, read only: any extended key in move
					# mode ends the map's menu loop, Esc too, and the caller's ResolveMovement takes the wilderness step at
					# the facing). Ours only left move mode. The heading's diagonals (odd) aren't ours' steps: none taken.
					# Combat 223: the step is at the party's facing (the save's 0xA03, DS:0xC075; Pools' mapState.facing), not
					# the heading cell: the original's slots G and H hold 0 there facing W and S, and H loaded keeps 0.
					var hd := _vm.read_byte(String(kc.get("heading", "0")).hex_to_int())
					if bool(kc.get("heading_is_facing", false)):
						hd = int(_facing) * 2
					if hd < 8 and (hd % 2 == 0 or bool(kc.get("diagonals", false))):
						_kov_step(hd)
			return true
		if _kov() and bool(_kov_cfg().get("diagonals", false)) and KOV_DIAGONAL_KEYS.has(key):
			if _kov_from.x < 0:
				_kov_step(int(KOV_DIAGONAL_KEYS[key]))
			return true
		if event.is_action("ui_up") or event.is_action("ui_down") or event.is_action("ui_left") or event.is_action("ui_right"):
			return false
		return key in [KEY_A, KEY_C, KEY_V, KEY_S, KEY_L, KEY_HOME, KEY_END, KEY_COMMA, KEY_PERIOD] \
				or key in WALK_FIRST_MEMBER_KEYS
	if key == KEY_M and not event.alt_pressed and not event.shift_pressed:
		_move_mode = true     # the menu routine's ClearBottomLine: row 24 only, the text box kept
		return true
	if key in [KEY_COMMA, KEY_PERIOD]:
		return true
	if event.is_action("ui_left") or event.is_action("ui_right"):
		EclVM.menu_step(_walk_words().size(), -1 if event.is_action("ui_left") else 1)
		return true
	if _party.is_empty():
		return false
	if _kov() and bool(_kov_cfg().get("menu_keeps_member", false)) and (event.is_action("ui_up") \
			or event.is_action("ui_down") or key in [KEY_HOME, KEY_END] or key in WALK_FIRST_MEMBER_KEYS):
		# Death Knights (game.json overland_walk menu_keeps_member; Combat 233, DOSBox slot H on the map of the lands: MOVE
		# ENCAMP, Down Down, ENCAMP VIEW showed SIR LOIN, f/W3; camp keeps its own member, BAND AIDA after camp's Down
		# Down, EXIT, ENCAMP VIEW, f/Z61; Talonius' Pools explore.pas MapMainMenu, read only: the area map's menu does
		# nothing with an extended key). Ours moved the member.
		return true
	if bool(GameData.game().get("menus", {}).get("walk_extended_keeps", false)) \
			and (key in [KEY_HOME, KEY_END] or key in WALK_FIRST_MEMBER_KEYS):
		# Death Knights (game.json menus walk_extended_keeps; Combat 235, DOSBox Dargaard Keep, lab combat234: Up Up Up on
		# the walking menu at 4,11 stepped the lit member 0 -> 6 -> 5 -> 4, f/gh2-gh4; End twice, End and Home then kept
		# MOONSHINE, f/go2, go3, go6, go7, VIEW hers f/go4; Talonius' Pools explore.pas MapMainMenu and viewchar.pas
		# SelectPrevNextChar, read only: only Up and Down step the member). Pool's: these keys light the first member.
		return true
	var at := clampi(_vm.selected, 0, _party.size() - 1)
	var was := at
	if event.is_action("ui_up"):
		at = posmod(at - 1, _party.size())
	elif event.is_action("ui_down"):
		at = (at + 1) % _party.size()
	elif key in [KEY_HOME, KEY_END] or key in WALK_FIRST_MEMBER_KEYS:
		at = 0
	else:
		return false
	# Main chat 318 (DOSBox pdlab, Pools' palace from a lab copy of H_p236_rc73, cr2 k25-k39: after the pool's WHO
	# picked TOMAS and the script's EXIT, Up lit NESSA, KELVAN, TOMAS, GARRET, ALWYN in turn from the walking member
	# HALDOR, TOMAS staying white until the lit member passed him; Talonius' Pools explore.pas MapMainMenu, read only:
	# DisplayRoster(current, False), SelectPrevNextChar, DisplayRoster(current, True): only those two rows are drawn).
	# Ours kept the script's TOMAS lit and lit no other.
	if _vm.after_lit >= 0 and _vm.after_lit != was:
		_stale_lit = _vm.after_lit
	elif _stale_lit == was:
		_stale_lit = -1
	_stale_press = false
	_vm.after_lit = -1
	_vm.selected = at
	_vm.walk_selected = at
	return true


## Chat 122 (GAME.OVR 0x3761-0x37DF; DOSBox, 7:23's wrong password): the whole-party-killed screen after a DAMAGE, one
## frame round the screen, the line in green at its top left, PRESS <ENTER>/<RETURN> TO CONTINUE on row 24.
func _draw_killed() -> void:
	_screen.clear()
	for c in 40:
		_screen.tile(c, 0, 22)
		_screen.tile(c, 23, 22)
	for r in range(1, 23):
		_screen.tile(0, r, 21)
		_screen.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		_screen.tile(p.x, p.y, 20)
	_screen.text(1, 1, EclVM.PARTY_KILLED, GameScreen.GREEN)
	_screen.text(0, 24, EclVM.PRESS_TO_CONTINUE, GameScreen.WHITE)
	_screen.update()


func _draw_screen() -> void:
	if _vm.killed_page and _vm.state == EclVM.State.MENU:
		_draw_killed()
		return
	if _lost:
		_draw_rejoice()
		return
	var body := _message.text
	var menu: Array = _walk_menu_words()
	var selected := 0
	var vertical: Array = []
	var who_label := ""
	var press24 := false
	if _vm._menu_kind != "who" or _vm.state != EclVM.State.MENU:
		_who_open = false
	if _door_options != "":
		menu = []      # chat 121: drawn below as the original's title and choices (see door_words)
	elif _vm.state == EclVM.State.MENU and not _vm.menu.is_empty() and _vm._menu_kind == "who":
		# WHO: the question on row 24 (magenta) with SELECT, the member picked on the party
		# list, the text box empty (lab, chat 22: the inn's WHO WILL PAY?).
		if not _who_open:
			_who_open = true
			_list_sel = clampi(_vm.selected, 0, _vm.menu.size() - 1)
			EclVM.menu_hl = 0      # chat 122: WHO is a list (0x2D669): the shared highlight on its first word
		body = ""
		menu = []
		who_label = _vm.text.strip_edges()
	elif _vm.state == EclVM.State.MENU and _vm._menu_kind == "press":
		menu = []
		press24 = true
	elif _vm.state == EclVM.State.MENU and not _vm.menu.is_empty():
		var cut := body.rfind("\n\n")
		if cut >= 0:
			body = body.substr(0, cut)
		menu = _vm.menu.duplicate()
		selected = clampi(_list_sel, 0, menu.size() - 1) if _vm.menu_vertical else EclVM.menu_lit(menu.size())
		if _vm.menu_vertical:
			vertical = menu
			menu = []
	elif _vm.state == EclVM.State.INPUT:
		menu = []
	elif _busy:
		menu = []
	elif _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		# The walking menu (see _menu_was_wild).
		var wild_mode: bool = _vm_block in _wild_blocks()   # game.json wild_mode_blocks (main 343, Combat 263's FYI)
		if wild_mode and _vm.on_overland and not _menu_was_wild:
			body = ""
			_message.text = ""
			_place_left = []     # chat 119: the whole screen is drawn again (DOSBox: LEAVE shows 26,27 E)
		_menu_was_wild = wild_mode
		selected = EclVM.menu_lit(_walk_words().size())   # chat 122: the shared highlight (DS:0x6B2B), not always AREA
	var view := _view_img
	if _area_view and not _vm.on_overland and _event_image == null:
		# Main chat 246 (DOSBox, check 1276: the Pit's 4,9 and 7,11 with the AREA map up, 3.17's PICTURE 18 before
		# A SLIGHT TANG OF LEMON and YOU SMELL BRIMSTONE, frames a4 and a7; PICTURE 255 after the text brings the map
		# back, a5 and a8): a script's picture draws over the AREA map. Ours kept the map.
		if _arrival_held != null and _area_last != null:
			# Main chat 247 (DOSBox, check 1278: the Thieves' Guild's 10,15 south into the sewers with the map up,
			# frames a1, a2): the old area's map stays while the new block's init types, as its 3D view does.
			view = _area_last
		elif _vm.read_byte(NO_COORDINATES) != 0:
			# Main chat 247 (DOSBox, check 1278, frames a3-a8: after the sewers' entry text, ECL2.3's init having set
			# the no-map byte, the 3D view and no map; A then says NOT HERE): the view's next draw in an area with no
			# AREA map turns the map off (Talonius' Curse mapview.pas DisplayMapView and Pool v1.3's, read only). Ours
			# drew the sewers' map and kept it, with no way to close it there.
			_area_view = false
		elif _status_cells_hide_map():
			_area_view = false
		else:
			view = _area_picture()
			_area_last = view
	var place := _place_line()
	var wild := _vm.on_overland and _event_image == null and not _area_view
	if _vm.on_overland:
		menu.erase("AREA")
	var search_shown := _searching
	if _vm.place_drawn.has("search") and _vm.place_drawn["at"] == [_pos.x, _pos.y, _facing]:
		search_shown = bool(_vm.place_drawn["search"])     # Pools: the line as an exit drew it (EclVM.init_mark)
	if search_shown:
		place += " SEARCH"
	if _vm.damage_page and press24:
		place = ""      # chat 114: the original's party redraw after a hit blanks the place line (DOSBox: 8:13's rocks)
	elif not _vm.place_blank.is_empty() and _vm.place_back_at_rest and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE] \
			and not _busy:
		_vm.place_blank = []      # chat 117: the walking screen after a NEW_ECL's arrival script redraws it
		_vm.place_back_at_rest = false
	elif not _vm.place_blank.is_empty():
		# ... and nothing but a redraw brings it back (chat 115, DOSBox: 4:10's fumes, 5:6's altar; EclVM.place_blank).
		if _vm.place_blank == [_pos.x, _pos.y, _facing]:
			place = ""
		else:
			_vm.place_blank = []
	# A DAMAGE page keeps its leading blank row (the original's cursor starts the first hit a row down).
	# The original printer's rows (START.EXE 0x77F8: PrintWrap; main chat 106, DOSBox: Rolf's and the clerk's texts).
	# Chat 128 (DOSBox, 3:0's " DOES ANYONE WANT TO GAMBLE?"): a text's leading spaces print (the printer skips spaces
	# only at a wrap, 0x77A4); only leading line breaks go. Ours had cut the spaces too (the question a column left).
	var shown := body.strip_edges(false, true)
	var seams := _vm.seams_of(body)
	if not press24 and not bool(GameData.game().get("text_keeps_leading_return", false)):
		# Silver Blades keeps them (main chat 277, DOSBox: the clerk's WHAT DO YOU DO? after PRINT_CLEAR "" and PRINT_RETURN
		# on row 18; game.json text_keeps_leading_return).
		shown = shown.lstrip("\n")
	if not seams.is_empty() and shown.length() < body.length():
		# The PRINTs' seams (PrintWrap; main chat 197) moved by the line breaks cut at the front.
		var cut := body.strip_edges(false, true).length() - shown.length()
		var moved := PackedInt32Array()
		for p in seams:
			if p > cut:
				moved.append(p - cut)
		seams = moved
	var lines := _wrap_body(shown, seams, body)
	var hidden := _typing_hidden()
	if hidden > 0:
		lines = _hide_typed(lines, hidden)      # P176: still typing
	_screen.message_runs = _message_runs(lines, shown, body.strip_edges(false, true).length() - shown.length(),
			_vm.colour_runs_of(body))
	var white := -1
	var vertical_word := ""
	if not vertical.is_empty():
		white = lines.size() + selected
		for it in vertical:
			lines.append(String(it))
		# Silver Blades (game.json menus.vertical_select, main chat 262; DOSBox ECL1.33's WHAT DO YOU DO? at the Well's
		# 4,1: SELECT lit on row 24; Talonius' Silver Blades eclmenu.pas EclVerticalMenu passes 'Select' to
		# MenuVertical, read only). Pool's row stays empty (lab, chat 13).
		vertical_word = String(GameData.game().get("menus", {}).get("vertical_select", ""))
		if vertical_word != "":
			menu = [vertical_word]
			selected = 0
	OverlayLook.last_view = view
	OverlayLook.last_wild = wild
	OverlayLook.last_overland = _vm.on_overland
	OverlayLook.last_place = place
	var note24 := _row24_note != "" and Time.get_ticks_msec() < _row24_until
	if _loading24 and (press24 or not menu.is_empty() or not vertical.is_empty()):
		_loading24 = false     # a menu or prompt takes row 24
	if note24 or _battle_begins:
		menu = []
	var lit := clampi(_vm.selected, 0, maxi(_party.size() - 1, 0))
	if _vm.list_lit >= 0 and ((_vm.typing_wait and _vm.state == EclVM.State.WAIT) or _vm.state == EclVM.State.MENU \
			or (_vm.state == EclVM.State.INPUT and EclScript.rule("input_keeps_list"))):
		# Chat 114: the list as last drawn. Chat 128 (DOSBox, 3:0's tavern on a step whose MAD MAN check runs its
		# LOAD_CHAR loop over the party, seed 11111122): at the script's own menus too (PRESS <RETURN>, IGNORE GRAB) the
		# original keeps THRENDER GRONE lit while the script has PHINEAS picked (End there lights THRENDER GRONE: the
		# pick wrapped round); ours lit PHINEAS.
		# Pools (rule input_keeps_list; main chat 337, *seen*: pdlab g337/pd/fy1_H_ckh k89-k99, the finale's INPUT_STRING
		# for the word after 0x8D99's LOAD_CHAR loop: HALDOR stays lit; ours lit NESSA, the loop's last; Talonius' Pools
		# eclvm.pas EclInputString, read only: ReadString only, no DisplayParty): the typed answer's list as last drawn.
		lit = clampi(_vm.list_lit, 0, maxi(_party.size() - 1, 0))
	elif _vm.after_lit >= 0 and _vm.after_lit < _party.size() and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		lit = _vm.after_lit    # Curse: the list as the script left it, until a redraw (rule exit_keeps_list, main chat 222)
	if who_label != "":
		lit = -1 if _list_sel < 0 else clampi(_list_sel, 0, maxi(_party.size() - 1, 0))   # -1: Escape un-lit him (chat 163)
	if _stale_press:
		# a prompt's stale row (rule press_step_two_rows) lasts until the list is drawn again
		if _vm.list_lit != _stale_list_at and not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
			_stale_press = false
			_stale_lit = -1
	elif not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		_stale_lit = -1      # a script's own drawing of the list (_move_menu_key, main chat 318)
	if _stale_lit >= _party.size():
		_stale_lit = -1
		_stale_press = false
	# Main chat 197 (DOSBox, the Pit's ALIAS, check 725): PARLAY's menu follows a one-space prompt (Talonius' Curse eclvm.pas
	# EclParlay, read only; Pool's the same, seen in DOSBox main chat 198, 4:21's dead elf): game.json parlay_col, both 1.
	_screen.menu_col = int(GameData.game().get("parlay_col", 0)) if _vm._menu_kind == "parlay" else 0
	var colour := _vm.text_colour if _vm.text_colour >= 0 else _vm.kept_colour_of(body)   # kept over a new block (main 313)
	_screen.message_colour = colour if colour >= 0 else GameScreen.GREEN   # Pools' PRINT colour
	_screen.stale_lit = _stale_lit
	_screen.draw_walk(view, _party, lit, place, lines, menu, wild, _vm.on_overland, selected if not _busy and _door_options == "" else -1, white)
	_screen.stale_lit = -1
	if vertical_word != "" and not menu.is_empty():
		_screen.forget_menu(24)     # the list's lines take the clicks; SELECT is the keys' (S, Enter)
	_overland_draw()
	if _vm.white_from >= 0 and vertical.is_empty() and _message.text.begins_with(body):
		# Chat 114 (DOSBox, 8:13's rocks): DAMAGE's hit lines are white under the script's green text. Rows as the
		# VM laid them out (a leading blank row stripped from `lines` shifts them). Main chat 206 (DOSBox, Curse 4.34's
		# teleporter: DAMAGE, then the script's one-word PRESS menu): they stay white under a script's menu (the
		# message text then carries the menu's words after the body).
		var all_rows := _wrap_body(body.strip_edges(false, true), _vm.seams_of(body), body)
		var shift := all_rows.size() - lines.size()
		var top := maxi(lines.size() - 6, 0)
		for i in range(maxi(_vm.white_from - shift, top), lines.size()):
			_screen.text(1, 17 + i - top, lines[i], GameScreen.WHITE)
		_screen.update()
	_draw_runes(lines)
	if who_label != "":
		_screen.party_clickable(_party.size(), lit)   # Combat Chat 13, mouse step 2: a WHO list's lines (Up / Down)
	if _battle_begins and not _battle_wait:   # over any row-24 note (Combat Chat 12: a load's GAME LOADED. hid it)
		_screen.text(0, 24, "A BATTLE BEGINS...", GameScreen.GREEN)   # GAME.OVR 0xE448 (Combat)
		_screen.update()
	elif note24:
		_screen.text(0, 24, _row24_note, _row24_colour)
		_screen.update()
	elif _pic_missing:
		_screen.text(0, 24, "PIC NOT FOUND".rpad(40), GameScreen.YELLOW)
		_screen.update()
	elif _loading24 and menu.is_empty() and vertical.is_empty():
		_screen.text(0, 24, "LOADING...PLEASE WAIT", GameScreen.GREEN)
		_screen.update()
	elif press24:
		var prompt := String(_vm.menu[0]) if not _vm.menu.is_empty() else EclVM.PRESS_TO_CONTINUE
		# GAME.OVR 0x37CD, colour 15; the printer's own PRESS ANY KEY TO CONTINUE is colour 13 (chat 114, DOSBox: 8:13's rocks)
		if prompt == EclScript.press_text() and EclScript.rule("page_press_own") and not _vm.press_plain:
			# Pools (main chat 317, *seen*: pdlab data/g317/pd/bd5_H_bd4 k19, tp1_H_tp k30): a DAMAGE's or the printer's page
			# waits on the game's own prompt, lit as WAIT_KEY's
			_screen.menu_line(24, [prompt], 0, 0)
			_screen.forget_menu(24)
		else:
			_screen.text(0, 24, prompt, 13 if prompt == EclVM.PRESS_ANY_KEY else GameScreen.WHITE)
		_screen.update()
	if not press24 and not note24 and _vm.row24_left != "" and ((not vertical.is_empty() and vertical_word == "") or (menu.is_empty() \
			and who_label == "" and _vm.state not in [EclVM.State.IDLE, EclVM.State.DONE, EclVM.State.ERROR, EclVM.State.INPUT, EclVM.State.MENU])):
		# chat 114: DAMAGE's prompt left there (5:4's kitchen); chat 116: also while the script goes on with no menu
		# (DOSBox 8:13's roof: it stays while BEFORE YOU RECOVER, KOBOLDS ARRIVE. types, until A BATTLE BEGINS...)
		if _vm.row24_left == EclVM.WALK_MENU_LEFT:
			# chat 117: the walking menu a step left there, as drawn (AREA lit), not clickable while the script runs
			var words := _walk_menu_words()      # chat 119: the wilderness's has no AREA (DOSBox, Phlan's east edge)
			_screen.menu_line(24, words, 0, 0)
			_screen.forget_menu(24)
		elif _vm.row24_left == EclVM.ENC_MENU_LEFT:
			# P211: the encounter menu as chosen, while THE MONSTERS FLEE. types (not clickable)
			_screen.menu_line(24, _vm.row24_words, 0, _vm.row24_lit)
			_screen.forget_menu(24)
		else:
			_screen.text(0, 24, _vm.row24_left, GameScreen.WHITE)
		_screen.update()
	if _vm.state == EclVM.State.INPUT and _typed.visible:
		# What's typed, as the original shows it (lab, chat 23, the Slums' booth: "WHAT DO YOU
		# SAY?" then O, H: " OH" in white on row 24 from column 1, no box, no cursor seen). P53.
		_screen.text(1, 24, _typed.text.to_upper(), GameScreen.WHITE)
		# Main chat 314 (Pools, *seen*: pdlab, the Eyes of Kalistes' WHO HELPED YOU?): a steady white block one cell past
		# the text (game.json "menus" "input_cursor"; Talonius' Pools textrend.pas ReadString, read only). Curse, Silver: none.
		if bool(GameData.game().get("menus", {}).get("input_cursor", false)) and _typed.text.length() + 1 < 40:
			_screen.img.fill_rect(Rect2i((_typed.text.length() + 1) * 8, 24 * 8, 8, 8), GameScreen.EGA[15])
		_screen.update()
	if who_label != "":
		_screen.text(0, 24, who_label, 13)
		_screen.menu_line(24, ["SELECT"], who_label.length() + 1, 0)
		_screen.update()
	if _door_options != "" and not _busy:
		# Chat 121 (GAME.OVR 0x17585: the menu's title in colour 13; DOSBox, 5:3's gate): "LOCKED." in magenta, then
		# the choices, the first one white; the text box as it was.
		var words := {"B": "BASH", "P": "PICK", "K": "KNOCK", "E": "EXIT"}
		var door_words := []
		for c in _door_options:
			door_words.append(words[c])
		_screen.text(0, 24, "LOCKED.", 13)
		_screen.menu_line(24, door_words, 8, EclVM.menu_lit(door_words.size()))   # chat 122: the shared highlight
		_screen.update()


## Curse's overland screen (main chat 191; CurseOverland): while 0x4BE6 is 0 and the village picture isn't up, the top
## is the overland picture with the party's place; the cursor blinks while a script menu waits (from when it began).
var _ov_timer: Timer
var _loaded_pic := -1
var _ov_menu_key := ""
var _ov_menu_since := 0
var _ov_shown := false


## Curse off the 3D view (0x4BE6 = 0): the overland map or a city's village picture; no area map is up.
## The walking screen's text rows: `shown` (the body, its trailing spaces and line breaks cut) laid out by PrintWrap.
## Death Knights (game.json text_keeps_trailing_space; Combat 233, DOSBox Cerberus' Zakarie, ECL3.80 0x983E's
## "...KRYNN.' ", frame o0): the last string's trailing space stays its last character, so the "'" before it is a chunk
## that no longer fits row 20 and goes alone to row 21 (Talonius' Pools DisplayMessageWindow, read only). Ours had cut
## the space, so the "'" was the string's last character and stayed on row 20. A row made only by those spaces isn't drawn.
func _wrap_body(shown: String, seams: PackedInt32Array, body: String) -> PackedStringArray:
	var lines := PrintWrap.lines(shown, 38, seams)
	if not bool(GameData.game().get("text_keeps_trailing_space", false)):
		return lines
	var right := body.strip_edges(false, true)
	var tail := body.substr(right.length())
	var kept := tail.length() - tail.lstrip(" ").length()
	if kept == 0:
		return lines
	var n := lines.size()
	lines = PrintWrap.lines(shown + " ".repeat(kept), 38, seams)
	while lines.size() > n and lines[lines.size() - 1] == "":
		lines.remove_at(lines.size() - 1)
	return lines


func _off_3d() -> bool:
	return CurseOverland.active() and (_vm.view_held if _vm.view_held >= 0 else _vm.mem[EclVM.VIEW_3D]) == 0


## Pools (main chat 340): the 3D view on (VIEW_3D 1) while the map of the lands' block still runs, no map loaded and no
## wall set (ECL1.17's 0x9653 before Priam's pages): the walking screen with an empty view.
## Combat 266: the view as held (EclVM.view_held: the caravan's CLEAR_BOX, then VIEW_3D 0 and PICTURE 145, keeps the frame).
func _walls_bare_3d() -> bool:
	return not _kov_cfg().is_empty() and not _off_3d() \
			and (_vm.view_held if _vm.view_held >= 0 else _vm.mem[EclVM.VIEW_3D]) != 0


func _overland_up() -> bool:
	return _off_3d() and (CurseOverland.village_id() < 0 or _loaded_pic != CurseOverland.village_id()) \
			and not _camp.visible and not _combat.visible


## Curse's full-screen picture other than the overland's (PICTURE 120 and up: ECL2.4's dream, PICTURE 120; the Standing
## Stones' TYRANTHRAXUS, 123; main chat 231, DOSBox, check 993): drawn across the top as the overland's, whatever 0x4BE6
## holds, until the next PICTURE. -1 when none is up.
func _big_pic() -> int:
	if not CurseOverland.is_big(_loaded_pic) or _loaded_pic == CurseOverland.picture_id() \
			or _camp.visible or _combat.visible:
		return -1
	return _loaded_pic


func _overland_draw() -> void:
	var big := _big_pic()
	if big >= 0:
		# Pools (main chat 308; pdlab, bane_p163b_phlan_camp k112-b113: Sasha's departure, BIGPIC 243's range 244-247
		# a slot every 0.13 s at its PRESS page): a big picture's palette turns as the overland's.
		var bkey := "big|%d" % big
		if bkey != _ov_menu_key:
			_ov_menu_key = bkey
			_cycle_tick(true)
		_screen.overland_top(CurseOverland.picture(_game_path, _vm_file, big, _cycle_steps), Vector2i(-1, -1), false)
		_big_marker(big)
		_screen.update()
		if GameData.game().has("palette_cycling") and not EgaPicture.cycle_preset(_game_path, big).is_empty():
			_ov_timer_start()
		elif _ov_timer != null:
			_ov_timer.stop()
		return
	if not _overland_up():
		if _ov_timer != null:
			_ov_timer.stop()
		_ov_menu_key = ""
		return
	var waiting := _vm.state == EclVM.State.MENU
	var key := "%d|%s" % [_vm.pc, str(_vm.menu)] if waiting else ""
	if not waiting and _cycle_walking():
		key = "walk|%s" % str(_pos)    # Pools: the walking menu is a menu loop too (its palette turns)
	if key != _ov_menu_key:
		_ov_menu_key = key
		_ov_menu_since = Time.get_ticks_msec()
		_cycle_tick(true)
	_ov_shown = waiting and CurseOverland.cursor_shown(Time.get_ticks_msec() - _ov_menu_since)
	_screen.overland_top(CurseOverland.picture(_game_path, _vm_file, -1, _cycle_steps), _overland_cursor(), _ov_shown)
	_big_marker(CurseOverland.picture_id())   # Pools' party mark on its area map (big_pictures.marker "pictures")
	_screen.update()     # (overland_cursor updates only with a cursor cell: Pools has none)
	if waiting or key.begins_with("walk|"):
		_ov_timer_start()
	elif _ov_timer != null:
		_ov_timer.stop()


func _ov_timer_start() -> void:
	if _ov_timer == null:
		_ov_timer = Timer.new()
		_ov_timer.wait_time = 0.02
		_ov_timer.timeout.connect(_overland_blink)
		add_child(_ov_timer)
	if _ov_timer.is_stopped():
		_ov_timer.start()


## Champions' overland marker (main chat 269; game.json big_pictures.marker): while the picture `picture` is up and the
## cell `flag` isn't 0, a sprite (CURSOR.DAX block 1: an 8x8 white frame, yellow inside) at the cell (1 + [x], 1 + [y]);
## steady, no blink (DOSBox, lab data/c269/krynn/eng: LEAVE from Throtl's outpost, ECL1.16, 3.5 s of frames).
func _big_marker(big: int) -> void:
	var m: Dictionary = GameData.game().get("big_pictures", {}).get("marker", {})
	var listed := false
	for pid in m.get("pictures", []):
		listed = listed or int(pid) == big
	if m.is_empty() or (int(m.get("picture", -1)) != big and not listed):
		return
	var cell := func(k: String) -> int: return _vm.read_byte(EclScript.to_engine(String(m.get(k, "0")).hex_to_int()))
	if m.has("flag") and cell.call("flag") == 0:    # Pools' (main chat 306) has no flag: the mark is always on its map
		return
	var name := String(m.get("file", ""))
	if not _dax_cache.has(name):
		var p := _game_path.path_join(name)
		_dax_cache[name] = DaxFile.open(p) if GameData.exists(p) else null
	var dax: DaxFile = _dax_cache[name]
	var id := int(m.get("block", 1))
	if dax == null or not dax.blocks.has(id):
		return
	var pic := EgaPicture.decode_any(dax.blocks[id])
	if pic == null or pic.frames.is_empty():
		return
	var at := Vector2i(1 + cell.call("x"), 1 + cell.call("y"))
	if at.x < 1 or at.y < 1 or at.x > 38 or at.y > 15:
		return
	var f: Image = pic.frames[0].duplicate()
	f.convert(_screen.img.get_format())
	if bool(m.get("clear_13", false)):
		# Pools (main chat 306): the mark's light magenta is clear (Load8x8Set / LoadPic's colour 13), the map shows through.
		for yy in f.get_height():
			for xx in f.get_width():
				if f.get_pixel(xx, yy).is_equal_approx(GameScreen.EGA[13]):
					f.set_pixel(xx, yy, Color(0, 0, 0, 0))
		_screen.img.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), at * 8)
		return
	_screen.img.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), at * 8)


func _overland_cursor() -> Vector2i:
	return CurseOverland.cursor_cell(_game_path, _vm.read_byte(EclScript.to_engine(CurseOverland.location_cell())))


func _overland_blink() -> void:
	if _ov_menu_key.begins_with("big|"):
		if _ov_menu_key != "big|%d" % _big_pic():
			_ov_timer.stop()
		elif _cycle_tick(false):
			_overland_draw()
		return
	var walking := _ov_menu_key.begins_with("walk|") and _cycle_walking()
	if not _overland_up() or (_vm.state != EclVM.State.MENU and not walking) or _ov_menu_key == "":
		_ov_timer.stop()
		return
	if _cycle_tick(false):
		_overland_draw()
		return
	if walking:
		return
	var shown := CurseOverland.cursor_shown(Time.get_ticks_msec() - _ov_menu_since)
	if shown != _ov_shown:
		_ov_shown = shown
		_screen.overland_cursor(CurseOverland.picture(_game_path, _vm_file, -1, _cycle_steps), _overland_cursor(), shown)


## Pools' palette cycling of the overland's picture (game.json palette_cycling; main chat 307; EgaPicture.cycle_preset;
## Talonius' Pools menucore.pas MenuHorizontal, read only): in a menu's loop a range turns once more than its delay x
## delay_mult hundredths have passed on the DOS clock (18.2 ticks a second) since it last turned, the count restarting
## at each menu; the turns stay with the picture (LoadBigPic keeps the palette while the same picture is loaded).
var _cycle_pic := -1
var _cycle_steps: Array = []
var _cycle_last: Array = []


## The walking menu waits with a cycling picture up (Pools: MapMainMenu's MenuHorizontal turns it as any menu does).
func _cycle_walking() -> bool:
	return GameData.game().has("palette_cycling") and _vm.state in [EclVM.State.IDLE, EclVM.State.DONE] and not _busy \
			and not EgaPicture.cycle_preset(_game_path, CurseOverland.picture_id()).is_empty()


## Moves the turns on (restart: a new menu, the counts begin again); true when a range turned.
func _cycle_tick(restart: bool) -> bool:
	if not GameData.game().has("palette_cycling"):
		return false
	var id := _big_pic()
	if id < 0:
		id = CurseOverland.picture_id()
	var preset := EgaPicture.cycle_preset(_game_path, id)
	var now := Time.get_ticks_msec()
	if id != _cycle_pic:
		_cycle_pic = id
		_cycle_steps = []
		_cycle_last = []
		for r in preset:
			_cycle_steps.append(0)
			_cycle_last.append(now)
	if preset.is_empty():
		return false
	if restart or Engine.time_scale > 1.0:
		for k in _cycle_last.size():
			_cycle_last[k] = now
		return false
	var mult := int(GameData.game().get("palette_cycling", {}).get("delay_mult", 1))
	var turned := false
	for k in preset.size():
		var ticks := int(preset[k][2]) * mult * 100 / 549 + 1    # BIOS ticks of 5.49 hundredths
		var period := roundi(ticks * 54.925)
		if now - int(_cycle_last[k]) >= period:
			_cycle_steps[k] = int(_cycle_steps[k]) + 1
			# The original polls without pause, so it turns on the tick itself: ours' timer (20 ms) catches up.
			_cycle_last[k] = int(_cycle_last[k]) + period if now - int(_cycle_last[k]) < 2 * period else now
			turned = true
	return turned


## PRINT_RUNES (EclVM.RUNE_BASE): the text box's runes over the blanks GameScreen.text_box left for them, and a
## CLEAR_BOX's rune page over the whole view window (rows 1-15, no inner frame), white, glyph code + 1 (main chat 109,
## DOSBox: 5:4's paper on row 18 from column 1; 4:21's elf scroll from screen (16, 40), then (8, 56), (8, 72)).
func _draw_runes(lines: PackedStringArray) -> void:
	var drawn := false
	var start := maxi(lines.size() - 6, 0)
	for i in range(start, lines.size()):
		var line := lines[i]
		for col in line.length():
			var c := line.unicode_at(col)
			if c >= EclVM.RUNE_BASE and c < EclVM.RUNE_BASE + 0x100:
				_screen.put_glyph_px((1 + col) * 8, (17 + i - start) * 8, c - EclVM.RUNE_BASE + 1, GameScreen.WHITE)
				drawn = true
	if _vm.runes_shown:
		_screen.img.fill_rect(Rect2i(8, 8, 120, 120), Color.BLACK)
		for row in _vm.rune_lines.size():
			var r: String = _vm.rune_lines[row]
			for col in r.length():
				var x := (16 if row == 0 else 8) + col * 8   # the first line one column in (DOSBox, the elf's scroll)
				if x + 8 <= 128:
					_screen.put_glyph_px(x, 40 + row * 16, r.unicode_at(col) - EclVM.RUNE_BASE + 1, GameScreen.WHITE)
		drawn = true
	if drawn:
		_screen.update()


## AREA: the overhead map in the view window, as the original draws it (chat 124; GAME.OVR 0x2E8F7, reached from
## AREA's entry 0x170B3 through the view's draw 0x2EEF4 while DS:0x6AAC is set): an 11 x 11 window of 8-pixel
## tiles round the party, its corner (x - 5, y - 5) kept within 0..5 (the 16 x 16 map, so the party is off centre
## near an edge); each square is symbol 0x104 + its walls (north 1, east 2, south 4, west 8: any wall nibble,
## doors included), the party's square then symbol 0x100 + its facing (the arrows). Symbols 0x100-0x11E are
## 8X8D1.DAX block 202 (symbol set 4, loaded at 0xEA81). Every square of the map is shown, seen or not.
func _area_picture() -> Image:
	var im := Image.create(88, 88, false, Image.FORMAT_RGBA8)
	im.fill(Color.BLACK)
	# Pools (game.json area_symbols file; main chat 317, *seen*: pdlab data/g317/pd/dc6_H_p172s_wagon_door k31, the
	# Descent's AREA: Talonius' Pools gameinit.pas and sym8x8.pas, read only: symbol set 1 is 8X8D0's block 202).
	var syms: Dictionary = GameData.game().get("area_symbols", {})
	if _area_tiles.is_empty():
		var dax := DaxFile.open(_game_path.path_join(String(syms.get("file", "8X8D1.DAX"))))
		if dax != null:
			var blk: PackedByteArray = dax.blocks.get(202, PackedByteArray())
			if EgaPicture.vga_game():
				# Pools: a VGA picture, each byte a slot of the block's own palette (as its wall sets: WallSet).
				_area_tiles = WallSet._vga_tiles(blk)
				_area_pal = WallSet.vga_palette(blk)
			else:
				_area_tiles = WallSet._tiles_from(blk)
	# Death Knights' block 202 holds its frame and moons first: the walls' 16 symbols from 25, the arrows from 41
	# (game.json area_symbols; Combat 212, DOSBox: lab combat212 o_area.png at 6,9 S, green lines on magenta and the
	# arrow south, as Talonius' Pools of Darkness view3d.pas DrawAutoMap, read only: base + the wall bits, arrow + facing).
	var wall_base := int(syms.get("walls", 4))
	var arrow_base := int(syms.get("arrows", 0))
	if _area_tiles.size() < wall_base + 16:
		return im
	var map: GeoMap = _maps[_map_index].map
	var left := clampi(_pos.x - 5, 0, 5)
	var top := clampi(_pos.y - 5, 0, 5)
	for row in 11:
		for col in 11:
			var bits := 0
			for side in 4:
				if map.wall(left + col, top + row, side) != 0:
					bits |= 1 << side
			_area_tile(im, col, row, _area_tiles[wall_base + bits])
	_area_tile(im, _pos.x - left, _pos.y - top, _area_tiles[arrow_base + (int(_facing) & 3)])
	return im


var _area_tiles: Array[PackedByteArray] = []
var _area_pal := PackedByteArray()     # a VGA game's AREA symbols' palette (768 bytes; empty: EGA)


func _area_tile(im: Image, col: int, row: int, tile: PackedByteArray) -> void:
	if col < 0 or row < 0 or col > 10 or row > 10:
		return
	for i in 64:
		var c: Color = GameScreen.EGA[tile[i] & 15]
		if _area_pal.size() == 768:
			var p: int = tile[i] * 3
			c = Color8(_area_pal[p], _area_pal[p + 1], _area_pal[p + 2])
		im.set_pixel(col * 8 + i % 8, row * 8 + i / 8, c)


func _exit_tree() -> void:
	GameCopy.finish()
	if _vm != null and _vm.coverage != null:
		_vm.coverage.save()
	if _shadow != null:
		_shadow.coverage.save()


## Dev shortcut (M6, PlayBot): moves the party to `pos` facing `facing` in script block
## `block` of ECL<file> (entering it, with its init, when it isn't the current one), or in
## the current area when `block` < 0; pos.x < 0 keeps where the init put the party. Debug
## builds only. Returns false if refused.
func dev_teleport(file_no: int, block: int, pos: Vector2i, facing: int) -> bool:
	if not DevShortcuts.allowed():
		return false
	if _vm.on_overland and block < 0:
		return false     # a square of the wilderness band: not supported
	if block >= 0 and (block != _vm_block or file_no != _vm_file):
		_enter_script(file_no, block)
		if _vm.state == EclVM.State.MENU:
			return false
	if pos.x < 0:
		return true        # where the area's init placed the party
	_pos = pos
	_facing = (facing & 3) as DungeonView.Dir
	_sync_position_to_vm(_facing)
	_walls_for = -1
	_pending_move = -1
	_after_vm()
	return true


## Dev (M6 coverage runs): the game's state between steps, in memory: place, script (its
## memory, dice and any open menu), party. Debug builds only.
## Lab (chat 16): the game saved here and loaded again, as load_original_save does it: the
## area's init runs from the script image with the saved flags (0x4900-0x52FF, the per-visit bytes
## too) and keeps what it writes (chat 25, as the original); the square goes back as saved. Scripts test for it (0x49F2 already this block).
func dev_reload() -> bool:
	if _vm.ecl == null or _vm.on_overland or _busy or not _vm.state in [EclVM.State.IDLE, EclVM.State.DONE]:
		return false
	var at := _pos
	var facing := int(_facing)
	var image := _vm.mem.slice(EclScript.BASE, EclScript.BASE + _vm.ecl.code.size())
	_enter_script(_vm_file, _vm_block, true, false, true, image)
	_pos = at
	_facing = facing as DungeonView.Dir
	_sync_position_to_vm(_facing)
	_vm.state = EclVM.State.DONE
	_show()
	return true


func dev_snapshot() -> Dictionary:
	if not DevShortcuts.allowed():
		return {}
	var members: Array = []
	for m in _party:
		members.append(m.clone())
	return {"map_index": _map_index, "pos": _pos, "facing": int(_facing), "file": _vm_file,
		"block": _vm_block, "vm": _vm.fork(null), "party": members, "searching": _searching}


## Dev (M6 coverage runs): takes menu choice `i` as the keys would (any menu, any length).
func dev_choose(i: int) -> void:
	if _vm.state != EclVM.State.MENU or i < 0 or i >= _vm.menu.size():
		return
	if _vm._menu_kind == "who" or _vm.menu_vertical:
		_list_sel = i
	else:
		EclVM.menu_hl = i
	_message.text = ""
	if dev_choice_hook.is_valid():
		dev_choice_hook.call(i)
	_vm.choose(i)
	_after_vm()
	_show()


## Puts the game back to a dev_snapshot (the snapshot stays as it was, for another use).
func dev_restore(s: Dictionary) -> bool:
	if not DevShortcuts.allowed() or s.is_empty():
		return false
	dev_restores += 1
	_timer.stop()
	_busy = false
	_type_ahead = null
	_walk_path.clear()
	_held_message = ""
	_pending_move = -1
	_event_image = null
	_message.text = ""
	_lost = false
	tour_stop = false
	for o in [_shop, _treasure, _camp, _temple, _party_menu, _sheet]:
		if o != null:
			o.visible = false
	_mode = Mode.WALK
	_map_index = int(s.map_index)
	_vm_map = _map_index
	_walls_for = -1
	_vm_file = int(s.file)
	_vm_block = int(s.block)
	_move_mode = false
	_vm.copy_from(s.vm)
	var members: Array[PartyMember] = []
	for m in s.party:
		var c: PartyMember = (m as PartyMember).clone()
		c.recalculate(_types)
		members.append(c)
	_party.assign(members)
	_vm.party = _party
	_pos = s.pos
	_facing = int(s.facing) as DungeonView.Dir
	_searching = bool(s.searching)
	_step_from = Vector2i(-1, -1)
	_arrival_on_move = false
	_arrival_pending = false
	_rest_script = false
	_deferred_arrival = false
	_deferred_then_arrive = false
	_synced = Vector3i(-1, -1, -1)
	_sync_position_to_vm(_facing)
	_show()
	return true


## The place line under the view: square, facing and time ("14,5 S 10:56").
func _place_line() -> String:
	if not _place_left.is_empty() and _place_left[1] == [_pos, _facing, _map_index] and _vm.on_overland:
		return String(_place_left[0])     # chat 119: into the wilderness too (3:14 15,4 E: "15,4 E 00:10" over the city)
	if _vm.on_overland:
		return _overland_place()
	var hide: bool = _vm.read_byte(NO_COORDINATES) != 0 and not bool(_status_cells().get("no_hide", false))
	if not _stale_view.is_empty() and not _stale_line_done and _stale_at == [_pos, _facing, _map_index]:
		# The square the original still shows (see _stale_view).
		var sp: Vector2i = _stale_view[0]
		var sf := int(_stale_view[1])
		_status_held = _stale_status
		var stale_line := "%s %s" % [_shown_facing(sf), GameClock.text(_vm)] if hide \
				else "%s %s %s" % [_shown_square(sp), _shown_facing(sf), GameClock.text(_vm)]
		_status_held = []
		return stale_line
	if not _init_line_facing.is_empty():
		if _init_line_facing[1] == [_pos, _facing, _map_index] and _vm.running_entry == 4 \
				and _vm.state not in [EclVM.State.IDLE, EclVM.State.DONE]:
			var held := int(_init_line_facing[0])
			return "%s %s" % [_shown_facing(held), GameClock.text(_vm)] if hide \
					else "%s %s %s" % [_shown_square(_pos), _shown_facing(held), GameClock.text(_vm)]
		_init_line_facing = []
	if not _place_left.is_empty():
		# The line as it stood when the step left the last area's map (see _place_left).
		if _place_left[1] == [_pos, _facing, _map_index] and _vm.place_drawn.is_empty():
			return String(_place_left[0])
		_place_left = []
	var clock := GameClock.text(_vm)
	if not _vm.place_drawn.is_empty():
		# The line as CALL 0x2C90 drew it, until the party turns or steps (EclVM.place_drawn; main chat 109), its
		# time too (chat 121).
		if _vm.place_drawn["at"] == [_pos.x, _pos.y, _facing]:
			hide = int(_vm.place_drawn["hide"]) != 0 and not bool(_status_cells().get("no_hide", false))
			clock = String(_vm.place_drawn.get("time", clock))
			_status_held = _vm.place_drawn.get("status", [])
		else:
			_vm.place_drawn = {}
	if _status_held.is_empty() and _step_line_held():
		_status_held = _vm.step_drawn["status"]
	var line: String
	if hide:
		# Where an area's script sets 0x49FB (Valjevo's castle, the pyramid, the graveyard,
		# Sokal Keep...) the original shows no square (START.EXE 0x35A6, lab chat 6).
		line = "%s %s" % [_shown_facing(_facing), clock]
	else:
		line = "%s %s %s" % [_shown_square(_pos), _shown_facing(_facing), clock]
	_status_held = []
	return line


## Silver Blades (game.json "status_cells", main chat 259; Talonius' Silver Blades charhlp.pas PrintPositionAndTime and
## types.pas statusX / facingOffset, read only): the place line prints the script cell x's low byte and the cell y for
## the square unless x is 255 (the party's own), and the facing moved on by the cell facing (twice over in the 3D view,
## among the eight names N NE E SE S SW W NW). Scripts keep their own coordinates there (ECL3.80 and 3.82 count 0-99 on
## a map that loops, ECL2.49-51 and the others; ECL1.32 turns the facing). DOSBox (save E, New Verdigris 14,7 N, cells
## 0x4CFD-0x4CFF poked 12, 34, 1, then a right turn): "12,34 S"; 7 and 3 after another: "7,34 E"; save G (ECL1.32 at
## 2,12 E, its init's table gives 43,36): "43,36 E 18:23". "no_hide": the square shows with the no-map byte 0x4BFB set
## too (Pool hides it, Curse's NO_AUTOMAP too; Silver Blades' line has no such test: save G has it set and shows 43,36;
## ours showed "E 18:23"). Pool and Curse: the party's square and facing.
func _status_cells() -> Dictionary:
	return GameData.game().get("status_cells", {})


## The status cells the place line shows now (Silver Blades): the refresh CALL's while its line stands, else the cells
## as they are; [] in a game without them.
func _status_shown_now() -> Array:
	if _status_cells().is_empty():
		return []
	if not _vm.place_drawn.is_empty() and _vm.place_drawn["at"] == [_pos.x, _pos.y, _facing] \
			and _vm.place_drawn.has("status"):
		return _vm.place_drawn["status"]
	if _step_line_held():
		return _vm.step_drawn["status"]
	return [_status_var(0), _status_var(1), _status_var(2)]


## Silver Blades: the step's line still stands (EclVM.step_drawn): the party where the step left it and nothing
## redrawn since; the status cells the step script wrote after it don't show until a redraw (main chat 282).
func _step_line_held() -> bool:
	var sd: Dictionary = _vm.step_drawn
	return not sd.is_empty() and sd["at"] == [_pos.x, _pos.y, _facing] and int(sd["draws"]) == _vm.draws_seen \
			and not _vm.on_overland


## A status cell (0: x, 1: y, 2: facing) as the place line shows it: as the last refresh CALL drew it while that line
## stands (EclVM.place_drawn "status", main chat 262), else as it is now.
func _status_var(i: int) -> int:
	if _status_held.size() == 3:
		return int(_status_held[i])
	return _vm.read_var(String(_status_cells()[["x", "y", "facing"][i]]).hex_to_int())


## Silver Blades: with the script's own square on the place line, the view's next redraw (a new block's, a script's
## refresh) turns the AREA map off (Talonius' Silver Blades mapview.pas DisplayMapView, read only); AREA still turns it
## on, and turns and steps keep it (DOSBox, save E with 0x4CFD at 7: the map up after A and after a turn).
func _status_cells_hide_map() -> bool:
	var sc := _status_cells()
	if sc.is_empty() or _vm.read_var(String(sc["x"]).hex_to_int()) == 255:
		return false
	return _area_on_at != [_vm.redraw_calls, _map_index]


## CLEAR_BOX's place line without the time where the game shows status cells (EclVM.place_text; Silver Blades: the
## script's square, "44,36 E" in the ruins' zone 8); "" elsewhere (the VM draws the party's own square).
func _clear_box_place() -> String:
	if _status_cells().is_empty():
		return ""
	var at := Vector2i(_vm.read_byte(EclVM.PARTY_X) & 15, _vm.read_byte(EclVM.PARTY_Y) & 15)
	return "%s %s" % [_shown_square(at), _shown_facing(_vm.read_byte(EclVM.PARTY_DIR) & 3)]


func _shown_square(at: Vector2i) -> String:
	var sc := _status_cells()
	if not sc.is_empty() and _status_var(0) != 255:
		return "%d,%d" % [_status_var(0) & 0xFF, _status_var(1) & 0xFF]
	return "%d,%d" % [at.x, at.y]


## Champions (game.json "facing_cell", main chat 282): the facing cell alone (its x and y cells hold the moons' day
## counts). DOSBox (klab, the Player's p408 save at 3,5 E, ECL3.82 0x4CFF poked 1, 2, 3, then ENCAMP: "3,5 S", "W", "N";
## the stair to SIR LEBAUM, ECL3.82 0x811B, writes it 1: "0,15 S" with the party facing E).
func _shown_facing(f: int) -> String:
	var sc := _status_cells()
	var off := 0
	if sc.is_empty():
		var fc := String(GameData.game().get("facing_cell", ""))
		if fc == "":
			return "NESW"[f]
		off = _vm.read_var(fc.hex_to_int())
	else:
		off = _status_var(2)
	var ix := (off * 2 + f * 2) if _vm.read_var(0x49E6) != 0 else (f * 2 + off)
	ix &= 0xFF
	if ix >= 8:
		ix -= 8
	return ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][ix % 8]


## A rest in camp is done: the clock moves on (the camp has already run the effects).
func _on_camp_rested(minutes: int) -> void:
	GameClock.add_minutes(_vm, minutes)
	_camp.place = _place_line()


## The automap's place for map `e`: its pages keyed by the area's own name (main 299: P239's per-level names would
## leave a save's walked mines under the old key; the stitch's part cell keeps the levels apart), titled by the level's.
func _automap_place(e: Dictionary, walls: WallSet = null) -> void:
	if _start_no_map and _vm.area_map.is_empty():
		return
	_automap.place(e.map, "%s:%d" % [e.file, e.id], _pos, int(_facing), _area_name(e, false).to_upper(), walls)
	_automap.title = _area_name(e).to_upper()


## A decoded map's area name: the areas table (content/poolrad/areas.json) by the running script's data set
## and block when walking, else by the map's (GEO<n>.DAX, block), else the old short table, else "unnamed area" (P111, Jeremy: the full map's title said
## UNNAMED AREA in Podol Plaza; the table names all 29 areas). Our addition.
## `levels`: an areas.json entry's name by a script cell (P239's mines' levels); off for the automap's page key.
func _area_name(e: Dictionary, levels: bool = true) -> String:
	var rd: Callable = _vm.read_var if levels else Callable()
	if _mode == Mode.WALK and _vm_file > 0:
		# Walking: the running script's area (a block may draw another block's map: 8:29's catacombs are
		# GEO8 block 32).
		var w := AreaNames.lookup(_vm_file, _vm_block, "", _pos, rd)
		if String(w.get("name", "")) != "":
			return w.name
	var digits := String(e.get("file", "")).to_upper().trim_prefix("GEO").get_slice(".", 0)
	if digits.is_valid_int():
		var a := AreaNames.lookup(int(digits), int(e.id), "", _pos, rd)
		if String(a.get("name", "")) != "":
			return a.name
	# The old short table is Pool's (P171, main chat 205: Curse's Tilverton was titled BUCCANEER BASE); every other game
	# names its areas in its own areas.json.
	if GameData.game_id() != "poolrad":
		return "unnamed area"
	return GeoMap.AREA_NAMES.get(e.id, "unnamed area")
