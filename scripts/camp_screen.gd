class_name CampScreen
extends Control
## Encamp, as the original shows it (Jeremy, 2026-11-12: every screen matches the original).
##
## Screens and keys from the lab (chat 10, save F, New Phlan 14,5):
##   CAMP: the adventure screen with the camp's fire (PIC 29, animated: frame 0, then frame 0
##     XOR frame 1, every 2 units of about 0.11 s), the party list (Home/End: who), the place
##     line ending "CAMPING", "THE PARTY MAKES CAMP..." (row 18), "CAMP:" (magenta) then
##     SAVE VIEW MAGIC REST ALTER EXIT. A chosen item's place carries over to the next menu.
##     Esc is EXIT in every menu.
##   SAVE: "SAVE WHICH GAME:" A to J, written in the original's own format (OriginalSave),
##     then "QUIT TO DOS" (yellow) YES NO with NO lit.
##   REST: "REST TIME: DD:HH:MM" (row 17, the field being set white), REST DAYS HOURS MINS
##     INC DEC EXIT at fixed columns (DAYS's hot key is Y). Y/H/M pick the field, Left/Right
##     too; INC/DEC add or take a day, an hour or 5 minutes (never below 0). While resting the
##     time counts down; when it's done the camp menu comes back with the clock moved on.
##     Interrupted: "THE PARTY IS RUDELY INTERRUPTED!" (white, row 19), then the area's
##     "rest interrupted" script (an encounter).
##   MAGIC: CAST MEMORIZE SCRIBE DISPLAY REST EXIT (no label). MEMORIZE and CAST open a page
##     (ropes at rows 0, 2, 23; "<NAME>'S" cyan and "SPELLS IN SPELL BOOK"/"SPELLS IN MEMORY"
##     green on row 1), the level in magenta at row 5, spells at column 3, the chosen one
##     white (Home/End), starting on the page's last spell; "CHOOSE SPELL:" then MEMORIZE
##     [NEXT] EXIT or CAST EXIT. MEMORIZE adds a rope at row 16 and "<NAME>" / "CAN MEMORIZE:"
##     / "    CLERIC SPELLS: n" / "MAGIC-USER SPELLS: n" below it. Leaving with spells chosen
##     shows "SPELLS TO BE MEMORIZED" ("*SLEEP" at column 2) with EXIT, then "MEMORIZE THESE
##     SPELLS?" (yellow) YES NO with NO lit. A character who can't memorize or cast: nothing
##     happens. CAST on a member: "CAST SPELL ON WHOM" SELECT EXIT on the adventure screen,
##     then "<NAME>" / "IS FULLY HEALED" there, and the spell list again.
##     CAST, more from the lab (chat 22, saves J and F at New Phlan 14,5), the same in camp and
##     from the adventure menu: a member with nothing memorized: "<NAME>" / "HAS NO SPELLS
##     MEMORIZED" (rows 18-19) for a moment, the menu unchanged. On the list page, with a
##     rope at row 16 and no spell lit: a combat-only spell: "<SPELL>" / "IS A COMBAT-ONLY
##     SPELL..." (green, rows 19-20), "LOSE IT?" (magenta) YES NO with YES lit, either answer
##     back to the list; a spell for the caster or the party: "<NAME>" (cyan) "CASTS" /
##     "<SPELL>" (rows 19-20), then each target's "<NAME>" / "IS SHIELDED" (rows 18-19) a
##     moment each, then the list without it. A member spell shows no CASTS line.
##     From the adventure menu (open_cast) the list opens at once; EXIT, or the last spell
##     cast, goes back to the adventure menu; the clock doesn't move.
##     DISPLAY: "DISPLAY" (white, column 16, row 1; Curse: none, a lit blank at 1,4), each member (cyan) from row 5, three rows
##     apart, the spell effects under them (column 2), EXIT.
##   ALTER: ORDER DROP SPEED ICON PICS EXIT.
##     ORDER: "PARTY ORDER:" SELECT EXIT; SELECT: "<NAME>" / "HAS BEEN SELECTED", PLACE EXIT,
##       and Home/End carry the selected member up and down the party.
##     DROP: "<NAME>" / "WILL BE GONE", "DROP FROM PARTY?" (yellow) YES NO with NO lit; NO:
##       the message area cleared, nothing said (main chat 87, DOSBox).
##     SPEED: "GAME SPEED = n (0=FASTEST 9=SLOWEST)", "GAME SPEED:" FASTER SLOWER EXIT (4 at
##       the start).
##     ICON: the icon editor. PICS: "MONSTERS ON  PORTRAITS ON  EXIT", M and P switch them.
## Not yet seen in the original (drawn the same way as the rest, to check): the heal message
## while resting, SCRIBE's list, "CAN'T BE CAST HERE". The memorized messages are read from
## its code (P35, _show_held).
##
## Rules (as documented by Pilgrim's reconstruction, checked in the lab: save J rested 24
## hours in the Slums' "dirty room" and Bakshi and Phineas each went from 4 to 5 HP):
## - Resting runs in 5-minute steps. Every 288 steps (24 hours) spent in this camp, everyone
##   not dead gains 1 HP; an unconscious character wakes with it. The count starts again
##   each time the party makes camp.
## - The area's "on rest" script sets how often rest may be interrupted: every `period`
##   steps, a d100 roll of `percent` or less ends it.
## - REST offers the time the party needs to memorize the spells picked under MAGIC (see
##   PartyMember "Spells"); while resting they are memorized one by one, then scrolls marked
##   under SCRIBE are copied into the spell book, 15 minutes a level.
## The game clock runs while resting (GameClock); the caller adds the minutes rested.

signal closed
signal save_requested(letter: String)
signal interrupted          # the area's "rest interrupted" script should run now
signal time_passed(minutes: int)   # a rest is done: the caller moves the clock on
signal start_memorized             # START MEMORIZED: every caster has had the MEMORIZE page

const STEPS_PER_HEAL := 288
## Steps shown per timer tick (REST_TICK s): a day about 0.2 s, as the original's (main chat 127's request 4; Combat Chat 58,
## DOSBox at speed 4, 3 days: 02:07:20 0.05 s in, a day in about 0.2 s, then THE WHOLE PARTY IS HEALED's Delay; the
## step loop itself has no wait at any game speed). Ours took 1.2 s a day: a key typed 0.3 s in stopped 6 hours in.
const STEPS_PER_TICK := 24
const REST_TICK := 1.0 / 60.0
const ANIM_UNIT := 0.11     # seconds per unit of a picture frame's delay (lab: 2 units, 0.22 s)
const MAGENTA := 13
const PROMPT := 14          # yellow

const CAMP_MENU := ["SAVE", "VIEW", "MAGIC", "REST", "ALTER", "EXIT"]
const CAMP_MENU_FIX := ["SAVE", "VIEW", "MAGIC", "REST", "ALTER", "FIX", "EXIT"]
const MAGIC_MENU := ["CAST", "MEMORIZE", "SCRIBE", "DISPLAY", "REST", "EXIT"]
const ALTER_MENU := ["ORDER", "DROP", "SPEED", "ICON", "PICS", "EXIT"]
## The script machine (main sets it before open): Silver Blades' ALTER LEVEL reads and writes its difficulty cell.
var vm: EclVM = null


## ALTER's words: Pool's and Curse's ALTER_MENU; Silver Blades' ORDER DROP SPEED ICON LEVEL EXIT (game.json alter_menu;
## Talonius' Silver Blades camp.pas CampAlterMenu, read only; DOSBox main chat 256, data/c256/fix/o_level.png).
static func _alter_items() -> Array:
	return GameData.game().get("alter_menu", ALTER_MENU)


## The difficulty cell (game.json difficulty.cell), -1 without one.
func _difficulty_cell() -> int:
	var dc := String(GameData.game().get("difficulty", {}).get("cell", ""))
	return dc.hex_to_int() if dc != "" and vm != null else -1


## The cell's value for NOVICE (game.json difficulty.base: Silver Blades' 0, Champions' 1, main chat 269).
static func difficulty_base() -> int:
	return int(GameData.game().get("difficulty", {}).get("base", 0))
const SAVE_LETTERS := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]
## The rest menu: [text, column, hot letter's place in the text].
## Pool's; a game's own comes from game.json camp_rest.menu, [text, column, hot letter's place, role] (_rest_table).
const REST_MENU := [["REST", 0, 0], ["DAYS", 7, 2], ["HOURS", 12, 0], ["MINS", 18, 0],
	["INC", 25, 0], ["DEC", 29, 0], ["EXIT", 35, 0]]
const YES_NO := ["YES", "NO"]
const FLAME_MENU := ["HOT", "COLD"]     # Curse's Fire Shield in camp (_flame_ask)
const LEVEL_WORDS := CharacterSheet.LEVEL_WORDS     # to 9TH: Silver Blades has 7th-level spells (Combat 158)
const LIST_TOP := 5
const DISPLAY_PAGE := 17              # DISPLAY's rows 5-21
## The effects DISPLAY names by their spell (GAME.OVR 0x1888D-0x188E6) and the ones it names itself (0x18979-0x18ACB).
const DISPLAY_SPELL_FX := [1, 2, 5, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 20, 21, 22, 23, 24, 25, 28, 29, 32, 33, 34,
	36, 37, 38, 39, 41, 42, 45, 46, 49, 51, 52, 53]
const DISPLAY_NAMES := {0x04: "STUDYING MANUAL OF BODILY HEALTH", 0x07: "TRAINING WITH MANUAL OF BODILY HEALTH",
	0x1B: "FEATHER FALL", 0x1F: "HELPLESS", 0x23: "PRAYER", 0x2C: "CAUSE DISEASE", 0x32: "DREADED MUMMY DISEASE",
	0x36: "REPULSED", 0x37: "POISONED", 0x3B: "REGENERATING", 0x3D: "FIRE RESISTANCE", 0x47: "INVISIBLE",
	0x48: "CAMOUFLAGED", 0x59: "DISPLACED"}

var _party: Array[PartyMember] = []
var _period := 0
var _percent := 0
var _rest_steps := 0        # 5-minute steps rested in this camp (for healing)
var _since_check := 0       # steps since the last interruption check
var _to_rest := 0           # 5-minute steps still to rest
var _field := 2             # 0 days, 1 hours, 2 minutes
var _resting := false
var _rng := RandomNumberGenerator.new()
var minutes_passed := 0     # minutes rested and not yet handed to the caller's clock
var place := ""             # the place line (the caller's), without "CAMPING"

var _scr: GameScreen
var _note := Label.new()    # what's said, for the bot's log
var _lines: Array = []      # the text box: [[text, colour], ...] from row 17
var _timer: Timer
var _anim: Timer
var _fire: Array[Image] = []
var _fire_delays: Array[int] = []
var _fire_frame := 0
var _fire_loop := 0           # the frame after the last (a VGA block's loop frame; 0 for EGA)
var _sheet: CharacterSheet

var spells: SpellTable = null      # set by the game before opening
## The anti-magic shell (ECL 0x49E5 above 0, the ruined castle's): set by main before opening.
var anti_magic := false
var _sel := 0                      # selected character
var _mode := "camp"   # camp save rest magic list pending confirm whom display alter order drop speed pics ask
## The lit word: the highlight every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B, EclVM.menu_hl; main chat
## 122, Combat Chat 55): what a menu here leaves lit, the next menu anywhere lights, and the other way round.
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _list_kind := ""               # memorize, cast, scribe
var _list: Array = []              # rows: [text, spell id or 0 for a heading]
var _cursor := 0
var _top := 0                      # the list's first row on the screen (a page, or the last page's overlap)
var _display_top := 0              # DISPLAY's first row on the screen
var _display_cursor := 0           # Curse's DISPLAY: the lit row (an index into _display_rows)
var _cast_id := 0
var _caster: PartyMember = null    # while choosing whom a spell is cast on
## CAST SPELL ON WHOM starts on the last target picked since MAGIC was opened (chat 83, DOSBox: LIRA's ENLARGE on
## CEDRIC, then REDUCE: the light starts on CEDRIC; the camp menu after EXIT has LIRA lit).
## The session's one target (EclVM.cast_target): VIEW's scroll / item pick shares it (main chat 347).
var _last_target: PartyMember:
	get: return EclVM.cast_target
	set(v): EclVM.cast_target = v
var _rng2 := RandomNumberGenerator.new()
var _hour_steps := 0
var _ordering := -1                # ORDER: the member being moved, or -1
## The original prints some messages (a member's name and what happened, the game speed) with
## a routine that redraws the rope under the view without its knot at column 16; the knot
## comes back when the whole screen is drawn again (lab: ORDER, DROP, a cast's result; not "THE PARTY MAKES CAMP...",
## "RUDELY INTERRUPTED" or GAME SPEED = n: main chat 160, DOSBox from a fresh camp, ALTER, SPEED, FASTER, EXIT, the
## knot stays throughout; ours had dropped it at SPEED and kept it off at ALTER and PICS).
var _plain_rope := false
## ALTER's SPEED: 0 fastest .. 9 slowest; scales the pause after each message. 1 when the program
## starts (GAME.OVR 0xE999); a loaded game brings its own (main.gd SPEED_CELL).
static var speed := 1
## ALTER's PICS. Pool: MONSTERS (the figures) and PORTRAITS. Curse (game.json menus.pics_animation; Combat Chat 126,
## DOSBox at sw10's camp, ALTER, P; Talonius' Curse camp.pas, read only): PICS ON / ANIMATION ON|OFF / EXIT, with
## pictures off only PICS OFF / EXIT; the same two bits of the save (2 pictures, 1 animation), so show_monsters holds
## PICS and show_portraits ANIMATION. Curse reads PICS nowhere else (the figures stay: monsters_shown()); ANIMATION
## OFF loads a picture's first frame only (portrait.pas).
static var show_monsters := true
static var show_portraits := true


static func pics_animation() -> bool:
	return bool(GameData.game().get("menus", {}).get("pics_animation", false))


## The figures in the view and over the map: Pool's MONSTERS; always in Curse.
static func monsters_shown() -> bool:
	# Death Knights' ALTER has no PICS (ORDER DROP SPEED ICON LEVEL EXIT): the figures always show (game.json
	# menus.monsters_always; Combat 212, DOSBox: lab combat212 o_alt.png, the commander's figure at 11,8, o_w65.png).
	return show_monsters or pics_animation() or bool(GameData.game().get("menus", {}).get("monsters_always", false))


## A picture's frames turn: always in Pool; Curse's ANIMATION ON. Death Knights (game.json menus.animation_from_save;
## Combat 217): no PICS in its ALTER, but the load takes the animation bit from the save's cell (game 0x4BFF bit 0,
## ours' PICS_CELL: GAME.OVR's loader in memory at linear 0x2A6A5 sets DS:0x8C54 from it, the picture loader tests
## 0x8C54, only the new game's init sets it to 1), as Silver Blades' rebuild (saveload.pas, portrait.pas, read only);
## off, a PIC shows its first frame only (DOSBox, lab combat217: slot B's 0, PIC 5 and PIC 24 held frame 0).
static func pictures_animate() -> bool:
	if bool(GameData.game().get("menus", {}).get("animation_from_save", false)):
		return show_portraits
	return show_portraits or not pics_animation()


## PICS's words, each lit with the space after it (the original's word runs to the next word's letter less one:
## DOSBox, Curse, the lit band is "PICS ON " and "ANIMATION OFF "; Pool lights in white text, the space unseen).
func _pics_items() -> Array:
	if pics_animation():
		if not show_monsters:
			return ["PICS OFF ", "EXIT"]
		return ["PICS ON ", "ANIMATION " + ("ON " if show_portraits else "OFF "), "EXIT"]
	return ["MONSTERS " + ("ON " if show_monsters else "OFF "),
		"PORTRAITS " + ("ON " if show_portraits else "OFF "), "EXIT"]
var _icon_editor: IconEditor
var _scrolls: Array = []          # SCRIBE list: PartyMember.scribable's rows
var _learn_timer := {}             # member -> steps until its next spell is memorized
## START MEMORIZED (QoL, Jeremy's P12): at BEGIN ADVENTURING each caster with free slots gets
## MEMORIZE's page; what's picked is memorized at once, with no rest and no time passing.
var _start_queue: Array = []       # members still to be offered the page
var _starting := false
var _walk := false                 # CAST from the adventure menu (open_cast): no camp
var _walk_menu: Array = []         # the adventure menu, shown under "HAS NO SPELLS MEMORIZED"


## The pause after a message, as a factor of the normal one (speed 4).
static func delay_scale() -> float:
	return (speed + 1) / 5.0


## P104 (Jeremy, QoL; Q39 on 2026-11-24: A): the screens' own text pauses (a camp spell's result lines, USES AN ITEM and
## a potion's or scroll's result lines, the ID answer, the hall's notes) run at the pace of the original's game speed 4
## whatever SETTINGS says, as a script's text does (main.gd TEXT_SPEED): text stays readable. No switch.
const TEXT_SPEED := 4


## P104 (Lead, 2026-11-24, after Q39: one rule everywhere, a line meant to be read is held at speed 4's pace): the
## rest's notes, the camp's refusals and HAS NO SPELLS MEMORIZED, the hall's and the shop's notes too. delay_scale's
## factor at TEXT_SPEED.
static func text_scale() -> float:
	return (TEXT_SPEED + 1) / 5.0


func _init() -> void:
	_note.visible = false
	add_child(_note)


func open(party: Array[PartyMember], period: int, percent: int) -> void:
	_party = party
	_period = period
	_percent = percent
	_rest_steps = 0
	_to_rest = 0                 # (_since_check carries over, as the original's 0x49FB)
	_resting = false
	_sel = clampi(_sel, 0, maxi(party.size() - 1, 0))
	_rng2.randomize()
	minutes_passed = 0
	_rng.randomize()
	if _scr == null:
		_build()
	_mode = "camp"
	_walk = false
	_plain_rope = false
	_pick = 3                    # carried over from ENCAMP (lab: REST lit)
	_own_light.clear()
	EclVM.menu_first("encamp")   # Curse: SAVE lit (main chat 185, DOSBox); Silver too (site "encamp")
	Rememorize.note_camp(party)
	# Death Knights' line has no dots (game.json camp_text; Combat 212, DOSBox: lab combat212 o_c1.png).
	_say_lines([["", GameScreen.GREEN], [String(GameData.game().get("camp_text", "THE PARTY MAKES CAMP...")), GameScreen.GREEN]])
	visible = true
	_anim.start(_fire_delay(0))
	_refresh()


## CAST from the adventure menu: the selected member's spells in memory at once, on the
## adventure screen (no fire, no CAMPING); `closed` when it's left.
func open_cast(party: Array[PartyMember], sel: int, walk_menu: Array) -> void:
	_party = party
	if _scr == null:
		_build()
	_sel = clampi(sel, 0, maxi(party.size() - 1, 0))
	_walk = true
	_walk_menu = walk_menu
	_last_target = null     # main chat 133 (DOSBox, check 499): the adventure menu's CAST lights the caster again
	_starting = false
	_plain_rope = false
	_lines = []
	_mode = "walk"
	_pick = 0
	minutes_passed = 0
	visible = true
	_open_list("cast")
	if _mode == "walk" and _lines.is_empty():
		_close_walk()          # someone who can't cast: nothing happens
	else:
		_refresh()


func _close_walk() -> void:
	_walk = false
	_lines = []
	visible = false
	closed.emit()


## START MEMORIZED: offers MEMORIZE's page to each caster in `party` with free slots. Returns
## false (and shows nothing) when nobody can memorize; otherwise `start_memorized` follows.
func open_start_memorize(party: Array[PartyMember], table: SpellTable) -> bool:
	_party = party
	spells = table
	_start_queue = []
	for m in party:
		if m.status == PartyMember.STATUS_OKAY and _can_learn(m):
			_start_queue.append(m)
	if _start_queue.is_empty():
		return false
	if _scr == null:
		_build()
	_starting = true
	_plain_rope = false
	visible = true
	_next_starter()
	return true


## Whether `m` has a free slot for a spell in its book (cleric and magic-user, levels 1-3; Curse 1-5).
func _can_learn(m: PartyMember) -> bool:
	for id in range(1, SpellTable.named_count() + 1):
		if m.knows(id) and spells.spell_class(id) in PartyMember.slot_classes() and spells.level(id) <= m.top_level() \
				and m.slots_left(spells, spells.spell_class(id), spells.level(id)) > 0:
			return true
	return false


func _next_starter() -> void:
	while not _start_queue.is_empty():
		var m: PartyMember = _start_queue.pop_front()
		_sel = _party.find(m)
		_mode = ""
		_open_list("memorize")
		if _mode == "list":
			return
	_starting = false
	visible = false
	start_memorized.emit()


## The spells being memorized are memorized now (START MEMORIZED).
static func learn_at_once(m: PartyMember) -> void:
	for i in m.memorized.size():
		m.memorized[i] = m.memorized[i] % PartyMember.LEARNING
	m.learn_hours = 0


func _build() -> void:
	ShopScreen._fill(self, 0)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	ShopScreen._fill(bg, 0)
	add_child(bg)
	_scr = GameScreen.new()
	add_child(_scr)
	# The campfire: PIC1.DAX's block 29 in Pool and Curse; Silver Blades' block 59 of its PIC file (game.json
	# camp_picture; Talonius' Silver Blades charhlp.pas DisplayNoncombatInterface, read only; its PIC4.DAX holds it;
	# DOSBox main chat 256, data/c256/fix/cmp_fix.png). The first PIC<n>.DAX holding the block.
	var fire_block := int(GameData.game().get("camp_picture", 29))
	for n in range(1, 10):
		var path := GameData.find_game_path().path_join("PIC%d.DAX" % n)
		if not FileAccess.file_exists(path):
			continue
		var dax := DaxFile.open(path)
		if dax != null and dax.blocks.has(fire_block) and EgaPicture.vga_game():
			# Pools: PIC 128, a VGA block (Talonius' Pools charhlp.pas DisplayNoncombatInterface loads PIC 128 when
			# camping, read only; DOSBox lab combat242 o4/k02): its frames whole, back to its loop frame after the last.
			var v := EgaPicture.decode_vga_anim(dax.blocks[fire_block])
			if v != null:
				_fire = v.frames
				_fire_delays = v.delays
				_fire_loop = clampi(v.loop_first, 0, maxi(v.frames.size() - 1, 0))
			break
		if dax != null and dax.blocks.has(fire_block):
			_fire = EgaPicture.xor_frames(dax.blocks[fire_block])
			var pic := EgaPicture.decode_animated(dax.blocks[fire_block])
			if pic != null:
				_fire_delays = pic.delays
			break
	_timer = Timer.new()
	_timer.wait_time = REST_TICK
	_timer.timeout.connect(_tick)
	add_child(_timer)
	_anim = Timer.new()
	_anim.one_shot = true
	_anim.timeout.connect(_next_fire)
	add_child(_anim)
	_sheet = CharacterSheet.new()
	_sheet.visible = false
	_sheet.visibility_changed.connect(func() -> void:
		if not _sheet.visible and visible:
			if not _walk and _mode == "camp":
				# Main chat 198 (DOSBox, both games: Pool's 4:21 camp and Curse's Zhentil Keep, VIEW then EXIT; Talonius'
				# camp.pas, read only, prints THE PARTY MAKES CAMP... once before the menu's loop): VIEW redraws the
				# screen, so the camp's box is empty on the way back.
				_say_lines([])
				# Pools (camp_own_lights; main chat 363, DOSBox pdlab g363/pd/vw363 k03: VIEW, Esc: the camp menu with VIEW
				# lit; Talonius' Pools camp.pas CampMainMenu puts its savedChoice back each time round, read only): the
				# camp's own light, not where the sheet left the shared one (ours lit SAVE).
				if _own_light.has("camp"):
					_pick = _own_light["camp"]
			_refresh())
	add_child(_sheet)


func _fire_delay(i: int) -> float:
	var d: int = _fire_delays[i] if i < _fire_delays.size() else 2
	return maxf(d, 1) * ANIM_UNIT


## The original turns the fire's frames only inside its menu routine (GAME.OVR 0x2CD72-0x2CDFC), and only for a
## menu whose caller asks for it (argument +0x0A: the camp's, MAGIC's, ALTER's and its ORDER, SPEED and PICS,
## SAVE WHICH GAME in camp, START.EXE's member picks in camp; not REST's 0x24535, the YES / NO questions' 0x2D9EA
## or the lists' 0x2D8AC) or while script cell 0x4AFF is not 0; then a frame per pass, its delay not waited. A SAVE
## writes slot 3's number, 0xFFFF, there (0x1FEC2) and the menu's return clears it (0x2CFAD): after a save QUIT TO
## DOS flickers the fire, after Esc at SAVE WHICH GAME it stands. Main chat 158, DOSBox at 3:0's camp (DS:0x6ABF
## watched): REST's menu, DROP FROM PARTY? and QUIT TO DOS stood; after a save 0.12 s a frame; elsewhere 0.22 s.
const FIRE_STILL := ["rest", "quit", "drop", "drop_sure", "ask", "shown", "stop_ask"]
const FIRE_FAST := 0.12     # a pass of the menu loop (DOSBox) when 0x4AFF is set
var _fire_fast := false


func _next_fire() -> void:
	if not visible or _fire.is_empty():
		return
	if _mode == "quit" and _fire_fast:
		_fire_frame = _fire_frame + 1 if _fire_frame + 1 < _fire.size() else _fire_loop
		_anim.start(FIRE_FAST)
	elif _mode in FIRE_STILL:
		_anim.start(_fire_delay(_fire_frame))
		return
	else:
		_fire_frame = _fire_frame + 1 if _fire_frame + 1 < _fire.size() else _fire_loop
		_anim.start(_fire_delay(_fire_frame))
	if _mode in ["camp", "save", "quit", "magic", "whom", "alter", "order", "speed", "pics"]:
		_refresh()


## For the bot's log: what the camp shows.
func state_text() -> String:
	return "CAMP %s | %s | %s" % [_mode, " / ".join(_party.map(func(m): return "%s %d" % [m.name, m.hp])), _note.text]


# --- START MEMORIZED setting (QoL) --------------------------------------------------------------

const START_MEMORIZED_KEY := "start_memorized"


## SETTINGS: START MEMORIZED ON (an addition, on unless turned off) or OFF (as the original:
## nothing memorized at the start; rest in camp to memorize).
static func start_memorized_on() -> bool:
	var c := ConfigFile.new()
	if c.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(c, START_MEMORIZED_KEY, true))


# --- FIX (QoL, P42; Jeremy 2026-11-14: an exception to the QoL pause) -----------------------------
# The sequels' FIX (Curse of the Azure Bonds on): one press is one rest just long enough for the
# party's clerics to cast and memorize again their first-level spells as Cure Light Wounds, then
# everyone is healed by those cures. Rules as Pilgrim's reconstruction reads them (fix_menu,
# format documentation only) and checked in DOSBox with Jeremy's own Curse of the Azure Bonds
# (Combat Chat 2: two FIXes of 5:15 each, 315 minutes = 240 + 5 slots x 15; the cures' total
# went to the hurt in party order, the first one first):
# - nothing when no one is hurt;
# - the cures already memorized by living, conscious members roll now (1d8 each, kept);
# - the rest: for each living, conscious member with first-level cleric slots, 4 hours plus
#   15 minutes a slot; the longest one; shortened by the whole number of times 27 HP a
#   healer exceeds the HP missing; it is a normal rest (spells memorized, may be interrupted);
# - unless interrupted: every first-level slot of those healers rolls 1d8 more, and the total
#   goes to the hurt in party order, each up to their maximum (dying -> unconscious).
# Press FIX again for another round. Curse of the Azure Bonds' Cure Serious / Critical Wounds
# don't exist in Pool of Radiance (cleric spells stop at the third level).

const FIX_KEY := "fix"


static func fix_on() -> bool:
	var c := ConfigFile.new()
	if c.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(c, FIX_KEY, true))


static func save_fix(on: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, FIX_KEY, on)
	c.save(GameData.SETTINGS_PATH)


## The camp menu: the original's, with FIX before EXIT when the setting is on (the sequels'
## menu, "CAMP:" then the items with no space: 40 columns). Curse's own menu has FIX always (game.json
## menus.camp_has_fix; DOSBox lab ck94 a1, Talonius' Curse campMenu, read only: main chat 199).
func _camp_menu() -> Array:
	var items: Array = CAMP_MENU_FIX if _has_fix() else CAMP_MENU
	if _rest_shut():
		items = items.filter(func(w): return w != "REST" and w != "FIX")
	return items


## Pools leaves REST and FIX out of the camp menu, and REST out of MAGIC's, where every rest is interrupted: the area's
## "on rest" script set a period of 1 and 100% (game.json camp_rest.hide_sure_rest; main chat 332, DOSBox: pdlab, a lab
## copy of p231_inn3 in Dark Phlan, Cadorna's planning room won, ENCAMP: SAVE VIEW MAGIC ALTER EXIT, g332 pl1 k17; ECL1.64's
## rest script writes 1 and 100 off the inn's squares; Talonius' Pools camp.pas CampMainMenu and CampMagicMenu, read only).
func _rest_shut() -> bool:
	return _period == 1 and _percent >= 100 and bool(GameData.game().get("camp_rest", {}).get("hide_sure_rest", false))


func _magic_items() -> Array:
	return MAGIC_MENU.filter(func(w): return w != "REST") if _rest_shut() else MAGIC_MENU


static func _has_fix() -> bool:
	return bool(GameData.game().get("menus", {}).get("camp_has_fix", false)) or fix_on()


var _fixing := false       # the rest under way is a FIX
var _fix_second := false   # Silver Blades: the FIX's second rest (CampFix.second_minutes) is under way
var _fix_pool := 0         # the cures rolled so far
var _fix_slots := 0        # first-level cleric slots of the healers (rolled after the rest)


static func _hp_lost(party: Array) -> int:
	var n := 0
	for m in party:
		n += maxi(m.hp_max - m.hp, 0)
	return n


var _fix_back := false      # the rest under way came from FIX (Death Knights lights FIX after it)


func _fix() -> void:
	var lost := _hp_lost(_party)
	if lost == 0:
		return
	_fix_back = true
	_fix_pool = 0
	_fix_slots = 0
	if CampFix.on():
		_fix_curse()
		return
	var most := 0
	var can := 0
	for m in _party:
		if m.status != PartyMember.STATUS_OKAY:
			continue
		for s in m.memorized:
			if s == 3:          # Cure Light Wounds, memorized
				_fix_pool += _rng.randi_range(1, 8)
		var slots: int = m.spell_slots[0][0]
		_fix_slots += slots
		if slots > 0:
			most = maxi(most, 240 + slots * 15)
			can += 27
	if can > lost:
		most /= can / lost
	# P75 (Jeremy: after FIX he had to REST): with REST REMEMORIZES on, FIX's rest is a rest as the
	# sequels' is: the plan's spells cast since go back in, and the rest lasts as long as they take.
	if spells != null and Rememorize.refill(_party, spells) > 0:
		for m in _party:
			if m.status == PartyMember.STATUS_OKAY:
				most = maxi(most, m.learn_minutes(spells))
	if most < 5:
		_fix_heal()
		return
	_fixing = true
	_rest_back = "camp"
	_to_rest = (most + 4) / 5
	_start_rest()


## Curse's FIX (scripts/game/camp_fix.gd): the memorized cures rolled, the rest from the cleric slots, then the slots'
## rolls and the heal unless interrupted.
var _fix_plan := {}


func _fix_curse() -> void:
	_fix_pool = CampFix.roll_memorized(_party, _rng)
	_fix_plan = CampFix.plan(_party)
	var most: int = _fix_plan.minutes
	if spells != null and Rememorize.refill(_party, spells) > 0:      # P75's QoL, as Pool's FIX above
		for m in _party:
			if m.status == PartyMember.STATUS_OKAY:
				most = maxi(most, m.learn_minutes(spells))
	if most <= 0:
		if CampFix.silver():     # no rest is an uninterrupted one: the heal, the second rest and the lines follow
			_fixing = true
			_rest_back = "camp"
			_to_rest = 0
			_stop_rest()
			return
		_fix_heal()
		return
	_fixing = true
	_rest_back = "camp"
	_to_rest = (most + 4) / 5
	_start_rest()


func _fix_heal() -> void:
	if CampFix.on():
		CampFix.heal(_party, _fix_pool, _fix_plan, _rng)
		_fix_pool = 0
		return
	for k in _fix_slots:
		_fix_pool += _rng.randi_range(1, 8)
	_fix_slots = 0
	for m in _party:
		if _fix_pool <= 0:
			break
		if not m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
			continue
		var want := mini(m.hp_max - m.hp, _fix_pool)
		if want <= 0:
			continue
		# As a cure spell heals (SpellCaster._heal: GAME.OVR 0x2C647): a member back above 0 HP is up again
		# (P82, Jeremy: after FIX, full HP but the names still red), and the diseased aren't healed.
		if not SpellCaster._heal(m, want):
			continue
		_fix_pool -= want
	_fix_pool = 0


static func save_start_memorized(on: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, START_MEMORIZED_KEY, on)
	c.save(GameData.SETTINGS_PATH)


# --- Drawing ------------------------------------------------------------------------------

func _say_lines(lines: Array) -> void:
	_lines = lines
	var t := PackedStringArray()
	for l in lines:
		if l[0] != "":
			t.append(l[0])
	_note.text = " ".join(t)


## "<NAME>" (cyan, row 18) and the message under it (green, row 19), as the original says
## what happened to someone.
func _say_name(name: String, message: String) -> void:
	_plain_rope = true
	_say_lines([["", GameScreen.GREEN], [name, GameScreen.CYAN], [message, GameScreen.GREEN]])


## A message line by line from row 18 (a member's name first, cyan, on its own line).
func _say(text: String) -> void:
	for m in _party:
		if text.begins_with(m.name + " "):
			_say_name(m.name, text.substr(m.name.length() + 1))
			return
	var lines: Array = [["", GameScreen.GREEN]]
	for w in PrintWrap.lines(text, 38):
		lines.append([w, GameScreen.GREEN])
	_say_lines(lines)


func _refresh() -> void:
	if _scr == null or not visible:
		return
	match _mode:
		"list", "pending", "confirm", "ask", "casting", "flame", "flame_said", "abort":
			_draw_list()
		"display":
			_draw_display()
		_:
			_draw_walk()
	_scr.update()


## Death Knights (game.json menus whom_select_only; Combat 223, DOSBox lab combat223 f/cg3, cw2: the adventure menu's
## CAST, CAST SPELL ON WHOM SELECT with no EXIT; Esc backs out, f/cw3): SELECT alone. Pools' rebuild (charhlp.pas
## SelectChar, read only) offers Select Exit there; DKK's doesn't show it.
func _whom_select_only() -> bool:
	return bool(GameData.game().get("menus", {}).get("whom_select_only", false))


func _whom_words() -> Array:
	return ["SELECT"] if _whom_select_only() else ["SELECT", "EXIT"]

## The member lit in the party list: none while CAST SPELL ON WHOM has its light off (main chat 93).
func _lit_member() -> int:
	return -1 if _mode == "whom" and _whom_off != 0 else _sel


func _draw_walk() -> void:
	if _walk:
		_scr.draw_walk(OverlayLook.last_view, _party, _lit_member(), OverlayLook.last_place, PackedStringArray(), [],
			OverlayLook.last_wild, OverlayLook.last_overland)
	else:
		var view: Image = _fire[_fire_frame] if not _fire.is_empty() else OverlayLook.last_view
		Automap.mini_blocked = true     # no mini-map over the camp: its place line is whole
		_scr.draw_walk(view, _party, _lit_member(), (place + " CAMPING").strip_edges(), PackedStringArray(), [])
		Automap.mini_blocked = false
		OverlayLook.camp_view = view
		OverlayLook.camp_place = (place + " CAMPING").strip_edges()
	if _plain_rope:
		_scr.tile(16, 16, 22)
	_draw_lines()
	match _mode:
		"walk":
			_scr.menu_line(24, _walk_menu, 0, EclVM.menu_lit(_walk_menu.size()))
		"camp":
			if GameData.game().get("camp_menu_label", true):
				_labelled("CAMP:", _camp_menu(), 5 if _has_fix() else 6)
			else:
				_scr.menu_line(24, _camp_menu(), 0, EclVM.menu_lit(_camp_menu().size()))     # Silver Blades: no label
		"save":
			_scr.text(0, 24, "SAVE WHICH GAME:", MAGENTA)
			# Curse lights the shared light's letter (game.json menus save_letters_lit; main chat 356, DOSBox: A after
			# SAVE); Pool's shows none.
			var save_lit := EclVM.menu_lit(SAVE_LETTERS.size()) \
					if bool(GameData.game().get("menus", {}).get("save_letters_lit", false)) else -1
			_scr.menu_line(24, SAVE_LETTERS, 17, save_lit)
		"rest":
			# Curse's FIX rests with no rest display; an interruption shows REST TIME (Talonius' Curse gametime.pas
			# CampRest(False), read only).
			if not (_fixing and CampFix.on()):
				_draw_rest()
			elif _interrupting:
				_draw_rest(false)
		"stop_ask":
			# Row 24 cleared first: STOP RESTING? YES NO alone (main chat 127, DOSBox data/c127/rk_x.png; ours drew it
			# over the rest menu's words, whose glyphs a space doesn't erase).
			_draw_rest(false)
			_scr.text(0, 24, "STOP RESTING?", MAGENTA)
			_scr.menu_line(24, YES_NO, 14, EclVM.menu_lit(YES_NO.size()))
		"magic":
			_scr.menu_line(24, _magic_items(), 0, EclVM.menu_lit(_magic_items().size()))
		"whom", "shown":
			_labelled("CAST SPELL ON WHOM", _whom_words(), 19)
		"alter":
			if GameData.game().get("camp_menu_label", true):
				_labelled("ALTER:", _alter_items(), 7)
			else:
				_scr.menu_line(24, _alter_items(), 0, EclVM.menu_lit(_alter_items().size()))
		"level":
			# ALTER LEVEL: the difficulty's words from column 0, no title, the cell's level lit (camp.pas
			# CampDifficultyMenu, read only; DOSBox main chat 256, data/c256/fix/o_level.png: VETERAN lit).
			var words: Array = GameData.game().get("difficulty", {}).get("menu", [])
			_scr.menu_line(24, words, 0, EclVM.menu_lit(words.size()))
		"order":
			# Pools (menus order_prompt; main chat 358, po358 k03; gdconsts.pas partyOrderPrompt): PARTY ORDER, no colon.
			var op := String(GameData.game().get("menus", {}).get("order_prompt", "PARTY ORDER:"))
			_labelled(op, ["PLACE" if _ordering >= 0 else "SELECT", "EXIT"], op.length() + 1)
		"drop":
			if _drop_pick():
				var q := "DROP %s FOREVER?" % _who().name
				_scr.text(0, 24, q, MAGENTA)
				_scr.menu_line(24, YES_NO, q.length() + 1, EclVM.menu_lit(YES_NO.size()))
			else:
				_scr.text(0, 24, "DROP FROM PARTY?", PROMPT)
				_scr.menu_line(24, YES_NO, 17, EclVM.menu_lit(YES_NO.size()))
		"drop_sure":
			_scr.text(0, 24, "ARE YOU SURE?", MAGENTA)
			_scr.menu_line(24, YES_NO, 14, EclVM.menu_lit(YES_NO.size()))
		"drop_pick":
			_scr.text(0, 24, "PICK CHARACTER", MAGENTA)
			_scr.menu_line(24, ["SELECT"], 15, 0)
		"speed":
			_labelled("GAME SPEED:", _speed_menu(), 12)
		"pics":
			var items := _pics_items()
			_scr.menu_line(24, items, 0, EclVM.menu_lit(items.size()))
		"quit":
			# Death Knights (game.json menus quit_prompt_colour 13; Combat 219, DOSBox lab combat219 f/y1): light magenta.
			_scr.text(0, 24, "QUIT TO DOS", int(GameData.game().get("menus", {}).get("quit_prompt_colour", PROMPT)))
			_scr.menu_line(24, YES_NO, 12, EclVM.menu_lit(YES_NO.size()))



## The text box from row 17; a line "<NAME> CASTS" has the name cyan, as has a line with a
## third value (the length of a cyan name at its start; P35).
func _draw_lines() -> void:
	for i in mini(_lines.size(), 6):
		var t: String = _lines[i][0]
		_scr.text(1, 17 + i, t, _lines[i][1])
		if _lines[i].size() > 2:
			_scr.text(1, 17 + i, t.left(int(_lines[i][2])), GameScreen.CYAN)
		if t.ends_with(" CASTS"):
			_scr.text(1, 17 + i, t.trim_suffix(" CASTS"), GameScreen.CYAN)


func _labelled(label: String, items: Array, col: int) -> void:
	_scr.text(0, 24, label, MAGENTA)
	_scr.menu_line(24, items, col, EclVM.menu_lit(items.size()))


func _draw_rest(with_menu := true) -> void:
	var minutes := _to_rest * 5
	var parts := [minutes / 1440, (minutes / 60) % 24, minutes % 60]
	_scr.text(1, 17, "REST TIME:", GameScreen.GREEN)
	for i in 3:
		var lit := i == _field and not _resting
		_scr.text(12 + 3 * i, 17, "%02d" % parts[i], GameScreen.WHITE if lit else GameScreen.GREEN)
		if i < 2:
			_scr.text(14 + 3 * i, 17, ":", GameScreen.GREEN)
	var table := _rest_table()
	for i in (table.size() if with_menu else 0):
		var it: Array = table[i]
		var s: String = it[0]
		var hot: int = it[2]
		if i == EclVM.menu_lit(table.size()) and GameScreen.inverse_highlight():
			# Curse: the lit word in inverse, resting or not (main chat 217, DOSBox: REST and ADD lit; check 845).
			_scr.text_inverse(it[1], 24, s, GameScreen.WHITE)
			continue
		for k in s.length():
			var white: bool = k >= hot if i == EclVM.menu_lit(table.size()) else k == hot
			if _resting and k == 0:
				white = true     # lab: while resting DAYS shows its D lit as well as its Y
			_scr.text(it[1] + k, 24, s[k], GameScreen.WHITE if white else GameScreen.GREEN)


## The page of the spell lists (and DISPLAY): ropes across at rows 0, 2 (and 16), 23.
func _page_frame(ropes: Array) -> void:
	_scr.clear()
	for r in ropes:
		for c in 40:
			_scr.tile(c, r, 22)
	for r in range(1, 23):
		_scr.tile(0, r, 21)
		_scr.tile(39, r, 21)
	for r in ropes:
		_scr.tile(0, r, 20)
		_scr.tile(39, r, 20)


## Rows of the list on a page. CAST's list fills rows 5-22 (Combat Chat 18, DOSBox: ELWEN's 21 rows, NEXT
## shows the last 18), and so does SCRIBE's (P150, Combat Chat 69, DOSBox: Jeremy's KABOOM, 35 rows: 18 a page,
## NEXT the last 18, PREV back to the top; ours paged 17, so NEXT, NEXT, PREV left the top's heading out of reach).
func _page_rows() -> int:
	# P169 (main chat 204): MEMORIZE's 11 rows (CAN MEMORIZE below) only on its own list; the TO MEMORIZE list is the
	# full page (Talonius' Curse and Pool SpellSelection, read only: selection type 0 down to row 22), so a cleric
	# with 5 and 5 picks no longer lost the 3RD LEVEL rows below the 11th.
	if _list_kind == "memorize" and not _mode in ["pending", "confirm"]:
		return 11
	if _list_kind == "cast" or (_list_kind == "scribe" and not _mode in ["pending", "confirm"]):
		return 18
	return 17


func _draw_list() -> void:
	_plain_rope = false
	var m := _who()
	var ropes := [0, 2, 23] if _list_kind != "memorize" or _mode != "list" else [0, 2, 16, 23]
	if not _lines.is_empty():
		ropes = [0, 2, 16, 23]
		# Champions writes a camp cast's pages inside the list's one window, no rope at row 16 (game.json menus
		# cast_page_rope false; main chat 364, DOSBox klab tr363/rn363_b_1, _3 at speed 4 and tr364/rn364_s9_1 at 9).
		if _mode == "casting" and not bool(GameData.game().get("menus", {}).get("cast_page_rope", true)):
			ropes.erase(16)
	if _list_kind == "memorize" and _mode == "list" and not bool(GameData.game().get("menus", {}).get("memorize_title_rope", true)):
		ropes.erase(2)     # Curse's memorize frame: no rope under the title (main chat 185, DOSBox; Talonius' DrawMemorizeFrame)
	elif not (_list_kind == "memorize" and _mode == "list") and not bool(GameData.game().get("menus", {}).get("list_title_rope", true)):
		ropes.erase(2)     # Silver Blades' list frame: none either (Combat 158, DOSBox o_scr2; Talonius' DrawListFrame)
	if _list_kind == "memorize" and _mode == "list" and _lines.is_empty() \
			and not bool(GameData.game().get("menus", {}).get("memorize_count_rope", true)):
		# Pools (Combat 242, DOSBox lab combat242 p4/k03: TOMAS's grimoire, the counts under no rope; Talonius' Pools
		# border.pas DrawListFrame draws the outer frame only, read only).
		ropes.erase(16)
	_page_frame(ropes)
	var book := GameData.word("spells_book", "SPELLS IN SPELL BOOK")     # Curse: IN GRIMOIRE (main chat 185, DOSBox)
	var title: String = {"memorize": book, "cast": "SPELLS IN MEMORY",
		"scribe": "SPELLS ON SCROLLS"}.get(_list_kind, book)
	if _mode in ["pending", "confirm"]:
		title = GameData.word("spells_to_scribe", "SPELLS TO BE SCRIBED") if _list_kind == "scribe" \
				else GameData.word("spells_to_memorize", "SPELLS TO BE MEMORIZED")
	var who := "%s'S" % m.name
	# Death Knights: the name in the roster's colour (light magenta when the can-level-up byte is set: game.json
	# name_level_up; Combat 218, DOSBox: BAND AIDA (1) magenta in combat216 f/R0, BOO BEGONE (1) in combat217 f/sq5,
	# SIR LOIN (0) cyan in combat216 f/N0; Talonius' Pools charhlp.pas DisplayCreatureName, read only).
	var who_col := GameScreen.name_color(m) if GameData.game().has("name_level_up") else GameScreen.CYAN
	_scr.text(1, 1, who, who_col)
	_scr.text(2 + who.length(), 1, title, GameScreen.GREEN)
	var rows := _page_rows()
	for i in range(_top, mini(_top + rows, _list.size())):
		var row: Array = _list[i]
		var r := LIST_TOP + i - _top
		if r >= 16 and not _lines.is_empty():
			# A message's box (the rope at row 16, rows 17-22) hides the list's rows there (Combat Chat 18,
			# DOSBox: ELWEN's 18 rows, HOLD PERSON / IS A COMBAT-ONLY SPELL..., ELWEN CASTS / BLESS; ours drew
			# both: main chat 45's "message box drawn over the camp's spell list").
			break
		if row[1] == 0:
			_scr.text(1, r, row[0], MAGENTA)
		else:
			var lit := i == _cursor and _mode in ["list", "pending"] and _lines.is_empty()
			if lit and GameScreen.inverse_highlight():
				_scr.text_inverse(2 if _mode in ["pending", "confirm"] else 3, r, row[0])     # Curse (main chat 185, DOSBox)
			else:
				_scr.text(2 if _mode in ["pending", "confirm"] else 3, r, row[0], GameScreen.WHITE if lit else GameScreen.GREEN)
			if _mode == "list" and _list_kind == "scribe" and row.size() > 2 and _marked(int(row[2])):
				if lit and GameScreen.inverse_highlight():
					# The mark is the line's own (" *" before the name), lit with it (DOSBox main 257 o_scr5: NESSA's
					# lit *DELAYED BLAST FIREBALL; both rebuilds' AddScrollSpellLine, read only; Combat 158).
					_scr.text_inverse(2, r, "*" + String(row[0]))
				else:
					_scr.text(2, r, "*", GameScreen.WHITE if lit else GameScreen.GREEN)
	if _mode == "list" and _list_kind == "memorize":
		# Silver Blades' DisplaySpellSlots (game.json menus memorize_counts_row 18; Talonius' Silver Blades camp.pas,
		# read only; DOSBox main chat 259, lab data/c259/st259/mem/mem1.png): the counts from row 18, no CAN MEMORIZE:
		# (the name its PrintCreatureMessage puts on row 18 is written over by the list's label).
		var r := int(GameData.game().get("menus", {}).get("memorize_counts_row", 0))
		if r == 0:
			_scr.text(1, 18, m.name, GameScreen.CYAN)
			_scr.text(1, 19, "CAN MEMORIZE:", GameScreen.GREEN)
			r = 20
		# Pools (Combat 244; Combat 242's request, DOSBox lab combat242 p12/k04: KELVAN's "     DRUID : 0  0" over
		# "MAGIC-USER : 0  0"; Talonius' Pools camp.pas DisplaySpellSlots, read only): a row for each list with any
		# allowance, the cleric's, the druid's, then the magic-user's (game.json menus memorize_count_labels' third).
		var order: Array = [0, 3, 1] if PartyMember.slot_classes().has(3) else [0, 1]
		for c in order:
			var counts := PackedStringArray()
			var any := false
			for l in range(1, m.top_level() + 1):
				if m.slots(c, l) > 0:
					any = true
					# Two characters at most: the original's count is a two-character string, so ORIGINAL'S BUGS' wrapped
					# 255 prints "25" (main chat 162, Talonius' Pool v1.3: DisplaySpellSlots' String[2]; main's bug 27).
					counts.append(str(m.slots_left(spells, c, l)).left(2))
				else:
					counts.append(" ")
			if c == 1 and not _specials_known(m).is_empty():
				_scr.text(1, r, "%s %d" % [_special_cfg().get("label", "   SPECIAL :"), _specials_left(m)], GameScreen.GREEN)
				r += 1
			if any:
				# Death Knights' labels (game.json menus memorize_count_labels; START.EXE 0xE466 / 0xE4A2, twelve
				# characters: "    Cleric :", "Magic-User :"; DOSBox lab combat216 f/N0, f/R0: "    CLERIC : 0  2  1  0").
				var labels: Array = GameData.game().get("menus", {}).get("memorize_count_labels", ["    CLERIC SPELLS:", "MAGIC-USER SPELLS:"])
				var label: String = labels[c] if c < 2 else (labels[2] if labels.size() > 2 else "     DRUID :")
				# Each count at its own column, three apart (Talonius' Curse, Silver Blades and Pools camp.pas
				# DisplaySpellSlots, read only; DOSBox pdlab main chat 359 g359/pd/mg359_p163a_start k05: "10 2  1"):
				# a two-digit count doesn't push the next one right.
				var cells := PackedStringArray()
				for cnt in counts:
					cells.append(cnt.rpad(2))
				_scr.text(1, r, "%s %s" % [label, " ".join(cells).strip_edges(false, true)], GameScreen.GREEN)
				r += 1
	_draw_lines()
	match _mode:
		"list", "casting":
			if _row24 != "":
				_scr.text(0, 24, _row24, GameScreen.WHITE)
			else:
				# Death Knights' menu right after the colon (game.json menus choose_spell_col 13; DOSBox lab combat216
				# f/N0, f/R0: CHOOSE SPELL:MEMORIZE).
				_labelled("CHOOSE SPELL:", _list_menu(), int(GameData.game().get("menus", {}).get("choose_spell_col", 14)))
		"ask":
			_scr.text(0, 24, "LOSE IT?", MAGENTA)
			_scr.menu_line(24, YES_NO, 9, EclVM.menu_lit(YES_NO.size()))
		"flame", "flame_said":
			_scr.text(0, 24, "FLAME TYPE:", MAGENTA)
			_scr.menu_line(24, FLAME_MENU, 12, EclVM.menu_lit(FLAME_MENU.size()))
		"abort":
			_scr.text(0, 24, "ABORT SPELL?", MAGENTA)
			_scr.menu_line(24, YES_NO, 13, EclVM.menu_lit(YES_NO.size()))
		"pending":
			if _memorize_keep():
				_scr.text(0, 24, "SPELLS OK?", MAGENTA)
				_scr.menu_line(24, _pending_menu(), 11, EclVM.menu_lit(_pending_menu().size()))
			else:
				# Pools' EXIT from column 0 (game.json confirm_spells pending_col; main chat 361, pdlab sd361 k10).
				_scr.menu_line(24, _pending_menu(), int(GameData.game().get("confirm_spells", {}).get("pending_col", 1)), 0)
		"confirm":
			var ask := "SCRIBE THESE SPELLS?" if _list_kind == "scribe" else "MEMORIZE THESE SPELLS?"
			# Pools' prompt magenta (game.json confirm_spells magenta; main chat 361, pdlab sd361 k11).
			_scr.text(0, 24, ask, MAGENTA if bool(GameData.game().get("confirm_spells", {}).get("magenta", false)) else PROMPT)
			# Silver Blades' prompt has no space before YES (game.json confirm_spells gap 0; main chat 360).
			var gap := int(GameData.game().get("confirm_spells", {}).get("gap", 1))
			_scr.menu_line(24, YES_NO, ask.length() + gap, EclVM.menu_lit(YES_NO.size()))


## The pending list's menu (SPELLS TO BE MEMORIZED / SCRIBED): EXIT, with NEXT and PREV as the list's own when it is
## longer than a page (P169, main chat 204).
func _pending_menu() -> Array:
	var items := _list_menu()
	if _memorize_keep():
		items[0] = "KEEP"
		return items
	items.remove_at(0)
	return items


## Death Knights' pending list (game.json menus memorize_keep; Talonius' Pools camp.pas CampMemorizeMenu and magic.pas
## SpellSelection 5, read only; DOSBox, Combat 218, lab combat218 f/T0, U1, V0): SPELLS TO MEMORIZE with 'SPELLS OK?'
## KEEP EXIT on row 24, KEEP lit. After the list: KEEP keeps the picks, EXIT (or Esc) drops them. MEMORIZE opened with
## picks pending shows this page first: KEEP keeps them and ends, EXIT drops them and opens the list (V0: SPECIAL : 1
## again). Pool's: EXIT, then MEMORIZE THESE SPELLS? YES NO.
func _memorize_keep() -> bool:
	return _list_kind == "memorize" and bool(GameData.game().get("menus", {}).get("memorize_keep", false))


var _pending_first := false


func _list_menu() -> Array:
	var items: Array = [{"memorize": "MEMORIZE", "cast": "CAST", "scribe": "SCRIBE"}[_list_kind]]
	if _top + _page_rows() < _list.size():
		items.append("NEXT")
	# PREV only with a spell above the page (chat 83, DOSBox: ELWEN's list at top 1, only "1ST LEVEL" above:
	# MEMORIZE NEXT EXIT; CEDRIC's at top 5: PREV).
	for i in mini(_top, _list.size()):
		if _list[i][1] != 0:
			items.append("PREV")
			break
	items.append("EXIT")
	return items


func _draw_display() -> void:
	_plain_rope = false
	_page_frame([0, 23])
	# Curse: no title; a vertical menu from row 4 (_display_list; its first row, a blank, lit as it opens).
	if not _display_list():
		_scr.text(16, 1, "DISPLAY", GameScreen.WHITE)
	# One list for the party, paged as the camp's lists: rows 5-21, NEXT / PREV, the last page showing the list's last
	# rows (main chat 156, DOSBox: p2c's seven members, NEXT shows BRAM to DIRTEN).
	var rows := _display_rows()
	var page := _display_page_rows()
	var top_row := LIST_TOP - 1 if _display_list() else LIST_TOP
	_display_top = clampi(_display_top, 0, maxi(rows.size() - page, 0))
	for i in range(_display_top, mini(_display_top + page, rows.size())):
		var row: Array = rows[i]
		var text := String(row[0])
		if _display_list() and i == _display_cursor:
			# The lit row in inverse from its first letter to its last (a blank row: one cell at column 1).
			var a := 0
			while a < text.length() - 1 and text[a] == " ":
				a += 1
			_scr.text_inverse(row[1] + a, top_row + i - _display_top, text.substr(a).strip_edges(false, true) if text.strip_edges() != "" else " ")
		else:
			_scr.text(row[1], top_row + i - _display_top, text, row[2])
	# Pools' NEXT EXIT from column 0 (game.json display_effects menu_col; main chat 360, dp359 k03).
	_scr.menu_line(24, _display_menu(), int(GameData.game().get("display_effects", {}).get("menu_col", 1)), 0)


## DISPLAY's rows: each member's name, the effects the original names, or " <NO SPELL EFFECTS>"; a blank row between
## members ([text, column, colour]; Curse's: a fourth field, whether the row can be lit).
func _display_rows() -> Array:
	var rows: Array = []
	if _display_list():
		# Curse: a blank first row (lit as DISPLAY opens), each member's name (a label, never lit), the effects (" " and
		# the name, column 1), a blank row after every member, the last too.
		# Pools: the blanks are headings too (never lit) and the names magenta (game.json display_effects blanks_lit,
		# name_colour; main chat 360, DOSBox pdlab g359/pd/dp359_p163a_start k03; Talonius' Pools camp.pas
		# CampDisplayMenu, read only).
		var dcfg: Dictionary = GameData.game().get("display_effects", {})
		var blanks := bool(dcfg.get("blanks_lit", true))
		var name_colour := MAGENTA if String(dcfg.get("name_colour", "")) == "magenta" else GameScreen.CYAN
		rows.append([" ", 1, GameScreen.GREEN, blanks])
		for m in _party:
			rows.append([m.name, 1, name_colour, false])
			var any := false
			for a in m.affects:
				var n := display_effect_name(int(a.effect))
				if n != "":
					rows.append([" " + n, 1, GameScreen.GREEN, true])
					any = true
			if not any:
				rows.append([String(GameData.game().get("display_effects", {}).get("none", " <NO SPELL EFFECTS>")), 1,
						GameScreen.GREEN, true])
			rows.append([" ", 1, GameScreen.GREEN, blanks])
		return rows
	for m in _party:
		if not rows.is_empty():
			rows.append(["", 1, GameScreen.GREEN])
		rows.append([m.name, 1, GameScreen.CYAN])
		var any := false
		for a in m.affects:
			var n := display_effect_name(int(a.effect))
			if n != "":
				rows.append([n, 2, GameScreen.GREEN])
				any = true
		if not any:
			rows.append([" <NO SPELL EFFECTS>", 1, GameScreen.GREEN])
	return rows


## Curse's DISPLAY is a vertical menu (menus.display_list): no title, rows 4-22, a lit row that Home / End (7 / 1) move
## with a wrap on the page and the list, past the names; the arrows do nothing; NEXT / PREV (PgDn / PgUp) turn a page
## keeping the lit row's place (main chat 211, DOSBox: lab data/c211/ck217 o08, o12, ck218 d0-d8; Talonius' Curse
## camp.pas CampDisplayMenu and menucore.pas MenuVertical, read only).
func _display_list() -> bool:
	return bool(GameData.game().get("menus", {}).get("display_list", false))


func _display_page_rows() -> int:
	return 19 if _display_list() else DISPLAY_PAGE


## Home / End on Curse's DISPLAY: one row up or down, wrapping on the page and at the list's end, then past names.
func _display_move(down: bool) -> void:
	var rows := _display_rows()
	var page := _display_page_rows()
	var n := rows.size()
	var i := _display_cursor + (1 if down else -1)
	i = _display_wrap(i, n, page, down)
	_display_cursor = _display_skip(rows, i, page, down)
	_refresh()


func _display_wrap(i: int, n: int, page: int, down: bool) -> int:
	if down:
		if i > _display_top + page - 1 or i > n - 1:
			i = _display_top
	else:
		if i < _display_top:
			i = _display_top + page - 1
		if i > n - 1:
			i = n - 1
	return i


func _display_skip(rows: Array, i: int, page: int, down: bool) -> int:
	var k := 0
	while k < page and not bool(rows[i][3]):
		k += 1
		i = _display_wrap(i + (1 if down else -1), rows.size(), page, down)
	return i


## NEXT / PREV on Curse's DISPLAY: the page turns (NEXT no further than the list's last page), the lit row keeps its
## place on the screen, then past a name.
func _display_turn(down: bool) -> void:
	var rows := _display_rows()
	var page := _display_page_rows()
	var rel := _display_cursor - _display_top
	_display_top = mini(_display_top + page, rows.size() - page) if down else maxi(_display_top - page, 0)
	_display_cursor = clampi(_display_top + rel, 0, rows.size() - 1)
	_display_cursor = _display_skip(rows, _display_cursor, page, down)
	_refresh()


func _display_menu() -> Array:
	var words: Array = []
	var n := _display_rows().size()
	if _display_top + _display_page_rows() < n:
		words.append("NEXT")
	if _display_top > 0:
		words.append("PREV")
	words.append("EXIT")
	return words


## DISPLAY's name for an effect (GAME.OVR 0x1887D-0x18AE0): a spell's effect by the spell's name ("FUNKY--" when no
## spell has it), fourteen others by their own words, any other effect not listed (""; a fighter's racial records).
func display_effect_name(effect: int) -> String:
	# Silver Blades names every effect from its own table (game.json display_effects; EffectNames, main chat 359).
	if EffectNames.configured():
		return EffectNames.label(SpecialAffects.saved_id(effect))     # the game's own number (effects_own turned back)
	if effect in DISPLAY_SPELL_FX:
		var n := spells.effect_name(effect)
		return "FUNKY--" if n.begins_with("EFFECT ") else n
	return DISPLAY_NAMES.get(effect, "")


# --- Menus ----------------------------------------------------------------------------------

## The light keeps the index of the word last chosen, in whatever menu comes next; past that menu's end it starts
## at the first word (main chat 91, DOSBox at 3:0's camp: ORDER's EXIT lights ALTER's DROP, PICS's EXIT SPEED, ICON's
## YES ORDER, ALTER's and MAGIC's EXIT the camp's EXIT, REST's EXIT (index 6) SAVE or CAST, DISPLAY's EXIT CAST,
## CAST's list EXIT MEMORIZE, MEMORIZE NEXT EXIT's EXIT SCRIBE).
func _to_menu(mode: String, items: Array) -> void:
	_mode = mode
	if _own_light.has(mode):
		_pick = _own_light[mode]
	if _pick < 0 or _pick >= items.size():
		_pick = 0
	_refresh()


func _show_menu() -> void:
	_to_menu("camp", _camp_menu())


## QoL 5 (Q10): SAVE opens the saved games' list in place of the letter prompt; a letter still saves at once.
var _save_list: SaveListScreen


func _open_save_list() -> void:
	if _save_list == null:
		_save_list = SaveListScreen.new()
		add_child(_save_list)
		_save_list.picked.connect(func(slot: String) -> void:
			_mode = "save"
			_act(slot))
		_save_list.cancelled.connect(_show_menu)
	_save_list.open("save", GameData.find_game_path())


func _magic_menu() -> void:
	# The MAGIC menu forgets the last target (main chat 133, DOSBox, check 497: CEDRIC's SLOW POISON on DORN, EXIT
	# from the list, CAST CURE LIGHT WOUNDS: CAST SPELL ON WHOM lights CEDRIC again; cast straight from the list it
	# lights DORN, chat 83's case). CAST's entry clears it, not the MAGIC menu's (main chat 347: the target stays after
	# MAGIC's EXIT, for VIEW's scroll pick, DOSBox w347/b05; Talonius' Curse camp.pas NoncombatCastMenu, read only).
	_to_menu("magic", _magic_items())


## Pools (game.json menus drop_pick; main chat 363, DOSBox pdlab g363/pd dr363 / ds363 / dy363 from p163a_start; Talonius'
## Pools chargen.pas DropCharacterMenu and viewchar.pas PickCharacter, read only): ALTER's DROP asks PICK CHARACTER SELECT
## (magenta; Esc back to ALTER), then DROP <NAME> FOREVER? and ARE YOU SURE? (magenta, NO lit), the camp's lines kept; after
## either answer ALTER with DROP lit, no line left. Pool's one DROP FROM PARTY? otherwise.
func _drop_pick() -> bool:
	return bool(GameData.game().get("menus", {}).get("drop_pick", false))


func _alter_menu() -> void:
	_ordering = -1
	_to_menu("alter", _alter_items())


var _rest_back := "camp"   # the menu REST was chosen from (lab: MAGIC's REST ends on MAGIC's menu)


func _rest_menu(from: String = "camp") -> void:
	_rest_back = from
	_mode = "rest"
	_resting = false
	_to_rest = 0
	if spells != null:
		var need := 0
		for m in _party:
			need = maxi(need, m.learn_minutes(spells))
		_to_rest = (need + 4) / 5
	_pick = clampi(_pick, 0, _rest_table().size() - 1)
	# INC and DEC start on the minutes at every REST, whatever word is lit (GAME.OVR 0x244F7; main chat 159).
	_field = 2
	_lines = []
	_refresh()


## Back from REST's menu to the camp's or MAGIC's, the shared light where it is.
func _rest_leave() -> void:
	if _rest_back == "magic":
		_magic_menu()
	else:
		_show_menu()


func _change(sign: int) -> void:
	var step: int = [288, 12, 1][_field]
	_to_rest = clampi(_to_rest + sign * step, 0, 288 * 99)
	_refresh()


# --- Resting --------------------------------------------------------------------------------

func _start_rest() -> void:
	if _to_rest <= 0:
		return
	_mode = "rest"
	_pick = 0
	_resting = true
	_rest_key = false
	_heal_note = false
	_hour_steps = 0
	_learn_timer.clear()
	_held.clear()
	if spells != null:
		for m in _party:
			m.learn_hours = 0
			# The study hours; each spell's 15 minutes a level follow (_learn_step).
			m.learn_hours = m.learn_study_hours(spells)
	_lines = []
	SpellCaster.rest_begins(_party)    # the clock's member flags, set as a REST begins (GAME.OVR 0x24AB1)
	_rest_go()
	_refresh()


## Resting stopped (Esc) or done: back to the camp menu, the clock moved on.
func _stop_rest() -> void:
	_resting = false
	_timer.stop()
	var second := false
	if _fixing:
		_fixing = false
		if _to_rest <= 0:
			if _fix_second:
				CampFix.cure_after(_party, _fix_plan, _sel)
			else:
				_fix_heal()
				second = CampFix.silver()
		_fix_second = false
	if minutes_passed > 0:
		time_passed.emit(minutes_passed)
		minutes_passed = 0
	# Silver Blades: after the first rest's heal, a second rest for the status cures the slots add, then the cures
	# once more (both run with no rest needed: CampRest of nothing is not interrupted; Talonius' Silver Blades camp.pas
	# CampFixMenu, read only; main chat 256's request).
	if second:
		var minutes := int(_fix_plan.get("second", 0))     # CampFix._sb_heal counted it (second_minutes)
		if minutes > 0:
			_fixing = true
			_fix_second = true
			_rest_back = "camp"
			_to_rest = (minutes + 4) / 5
			_start_rest()
			return
		CampFix.cure_after(_party, _fix_plan, _sel)
	if CampFix.silver() and not _fix_plan.is_empty() and not (_fix_plan.get("lines", []) as Array).is_empty():
		_fix_said()
		return
	_back_from_rest()


## Silver Blades' FIX: each cure's line as PrintCreatureMessage shows it (the name cyan, the words green under it, a
## PauseOnly: game speed x 100 ms, at speed 4's pace: P104), keys kept as a spell's text keeps them; then the camp menu.
func _fix_said() -> void:
	var lines: Array = _fix_plan.lines.duplicate()
	_fix_plan.lines = []
	_mode = "fix_said"
	for l in lines:
		_say(String(l))
		_refresh()
		await SafeWait.secs(self, TEXT_SPEED * 0.1 + 0.001)
		if not visible or _mode != "fix_said":
			return
	_lines = []
	_held_key.clear()
	_back_from_rest()


## Back to the menu REST came from (lab, Combat Chat 3: a rest begun from MAGIC's menu ends
## on CAST MEMORIZE SCRIBE DISPLAY REST EXIT).
func _back_from_rest() -> void:
	if _rest_back == "magic":
		# Curse leaves the shared light where REST's menu had it: R's place, so MAGIC lights CAST (game.json camp_rest
		# magic_back_keeps_light; main chat 356, DOSBox lab w356 b03; Talonius' Curse camp.pas RestForSpellPrep, read only).
		if not bool(GameData.game().get("camp_rest", {}).get("magic_back_keeps_light", false)):
			_pick = MAGIC_MENU.find("REST")
		_magic_menu()
	else:
		# Death Knights lights REST again (game.json camp_rest.back_on_rest; Combat 212, DOSBox: REST, R, the rest done:
		# SAVE VIEW MAGIC REST... with REST lit, lab combat212 o_c3.png); Pool's carries the REST menu's light (SAVE).
		# After FIX the light is back on FIX (Combat 216, DOSBox: the original's save A at Kalaman 6,11, FIX done: SAVE
		# VIEW MAGIC REST ALTER FIX EXIT with FIX lit, lab combat216 f/Y3.png).
		if bool(GameData.game().get("camp_rest", {}).get("back_on_rest", false)):
			_pick = maxi(_camp_menu().find("FIX" if _fix_back else "REST"), 0)
		elif _fix_back and bool(GameData.game().get("menus", {}).get("fix_keeps_light", false)):
			# Curse (game.json menus fix_keeps_light; main chat 355, DOSBox lab w355 s24 / r11; Talonius' Curse camp.pas
			# CampFixMenu leaves the light, read only): FIX lit again after its rest. Pool's: the REST menu's (SAVE).
			_pick = maxi(_camp_menu().find("FIX"), 0)
		_fix_back = false
		_show_menu()


## The rest's steps run on the clock: STEPS_PER_TICK each REST_TICK of real time, whatever the frame rate.
var _rest_from := 0


func _rest_go() -> void:
	_rest_from = Time.get_ticks_msec()
	_timer.start()


func _tick() -> void:
	var now := Time.get_ticks_msec()
	var n := clampi(int((now - _rest_from) / (REST_TICK * 1000.0) * STEPS_PER_TICK), 1, STEPS_PER_HEAL)
	_rest_from = now
	for i in n:
		if _to_rest <= 0:
			_stop_rest()
			return
		if _rest_key and _fixing and CampFix.on():
			_rest_key = false      # Curse's FIX reads no keys while it rests
		if _rest_key:
			# GAME.OVR 0x24B1D: with a key waiting, the rest stops before the next step and asks STOP RESTING? on row
			# 24 (magenta) with the shared Yes / No (0x2D9A0: NO lit, only Y or N answer) (main chat 126, DOSBox).
			_rest_key = false
			_timer.stop()
			_mode = "stop_ask"
			EclVM.menu_hl = 1
			_refresh()
			return
		_to_rest -= 1
		_rest_steps += 1
		minutes_passed += 5
		var news := SpellCaster.pass_time(_party, 5, true)
		if not news.is_empty():
			_say(news[news.size() - 1])
		if _rest_steps % STEPS_PER_HEAL == 0:
			_heal_day()
		_learn_step()
		var hit := _interrupt_check()
		var healed := _heal_note
		_heal_note = false
		if healed or not _held.is_empty():
			_notes_then(healed, hit)
			return
		if hit:
			_interrupt()
			return
	_refresh()


var _rest_key := false     # a key was typed during the rest (or its notes): the next step asks STOP RESTING?
var _heal_note := false    # this step printed THE WHOLE PARTY IS HEALED


## A step's notes, each a script DELAY with no key read (game speed x 225 ms): THE WHOLE PARTY IS HEALED (0x246D0),
## then the HAS MEMORIZED ones (_show_held); then an interruption if the step's roll called for it.
func _notes_then(healed: bool, hit: bool) -> void:
	_timer.stop()
	if healed and _resting and visible:
		_refresh()
		await SafeWait.secs(self, TEXT_SPEED * 0.225 + 0.001)     # P104: speed 4's pace
		_lines = []
		_refresh()
	if not _held.is_empty():
		await _show_held()
	elif _resting and visible and not hit:
		_rest_go()
	if hit and _resting and visible:
		_interrupt()


## The interruption check after each 5-minute step (GAME.OVR 0x24B9B, after the clock,
## effects, healing and memorizing): with the area's period above 0, a step counter (the
## original's word DS:0x49FB, cleared only at a new game 0xE980: it carries from one camp to
## the next) counts up to the period, goes back to 0 and the game's dice roll 1d100 (0x24BC4);
## <= the area's percent interrupts. Combat Chat 7 (Player 3's request): from the shared dice,
## so a lab run is the original's roll for roll; the check is made on a step that memorized a
## spell too (before, ours skipped it).
func _interrupt_check() -> bool:
	if _period <= 0:
		return false
	_since_check += 1
	if _since_check < _period:
		return false
	_since_check = 0
	var roll: int = (TpDice.random(100, "rest interrupted?") + 1) if TpDice.on else _rng.randi_range(1, 100)
	return roll <= _percent


func _held_then_interrupt() -> void:
	await _show_held()
	if _resting and visible:
		_interrupt()


## "THE PARTY IS RUDELY INTERRUPTED!" for a moment, then the area's script takes over.
## Still resting until then (the bot waits on _resting).
## The moment is a script DELAY (GAME.OVR 0x24C07: game speed x 225 ms, a plain Delay reading no keys): a key typed
## meanwhile stays in the buffer and the encounter's menu after takes the last one (main chat 125, DOSBox at 2:20,
## speed 4: F typed 0.45 s after R fled at COMBAT WAIT FLEE PARLAY). Main hands `typed_ahead` to its type-ahead:
## what the get-key reads from the keys typed meanwhile (KeyBurst, main chat 127).
var typed_ahead: InputEventKey = null
var _interrupting := false
var _interrupt_keys := KeyBurst.new()


func _interrupt() -> void:
	_timer.stop()
	# Curse (game.json camp_rest): YOUR REPOSE IS SUDDENLY INTERRUPTED! and PauseOnly's game speed x 0.1 s (Talonius'
	# Curse gametime.pas CampRest and textrend.pas PauseOnly, read only; Pool's 0.225).
	var cr: Dictionary = GameData.game().get("camp_rest", {})
	_say_lines([["", GameScreen.GREEN], ["", GameScreen.GREEN],
		[String(cr.get("interrupted", "THE PARTY IS RUDELY INTERRUPTED!")), GameScreen.WHITE]])
	_interrupting = true
	_refresh()
	typed_ahead = null
	_interrupt_keys.clear()
	await SafeWait.secs(self, TEXT_SPEED * float(cr.get("pause_s", 0.225)))     # P104: speed 4's pace
	_interrupting = false
	typed_ahead = _interrupt_keys.take()
	_resting = false
	_to_rest = 0
	_fixing = false        # an interrupted FIX heals no one
	# Lab (chat 22, save J resting at 14,5, twice): spells picked and not yet memorized are
	# lost; the next camp's REST TIME is 00:00:00 and they must be picked again.
	for m in _party:
		m.cancel_learning()
	_last_target = null
	visible = false
	_anim.stop()
	interrupted.emit()


var _held: Array = []   # P35: this step's HAS MEMORIZED / HAS SCRIBED messages, [name, verb, spell]


## P35 (GAME.OVR 0x246F8 -> 0x2A332, Combat Chat 3): each spell learnt while resting prints
## "<NAME>" (cyan) "HAS MEMORIZED" (green) on row 19 and the spell (green) on row 20, the rest
## screen staying, waits the game speed x 225 ms (START.EXE 0x709:0xDBE, no key) and clears
## the box (0x17E3); then the rest goes on (lab, New Phlan, save F: BROTHER SEAN HAS MEMORIZED /
## RESIST COLD, then DARKSTAR HAS MEMORIZED / SLEEP, each for a moment, then the camp menu).
## Ours pauses the rest's clock for each one the same way, at speed 4's pace whatever SETTINGS says (P104).
func _show_held() -> void:
	_timer.stop()
	while not _held.is_empty() and _resting and visible:
		var h: Array = _held.pop_front()
		var line := "%s %s" % [h[0], h[1]]
		_say_lines([["", GameScreen.GREEN], ["", GameScreen.GREEN], [line, GameScreen.GREEN, String(h[0]).length()],
			[String(h[2]).to_upper(), GameScreen.GREEN]])
		_refresh()
		await SafeWait.secs(self, TEXT_SPEED * 0.225 + 0.001)     # P104: speed 4's pace
		_lines = []
		_refresh()
	_held.clear()
	if _resting and visible:
		_rest_go()


## One 5-minute step of memorizing (see PartyMember "Spells"): the hours of study count
## down every 12 steps; then each spell takes 3 steps per spell level.
func _learn_step() -> void:
	if spells == null:
		return
	for m in _party:
		var t: int = _learn_timer.get(m, 0)
		if t > 0:
			t -= 1
		if t == 0 and m.learn_hours == 0 and _learn_timer.has(m):
			# GAME.OVR 0x24911: the scroll walk (0x247B3) first, then the memory (0x246F1), one copy a time;
			# each walk returns the next spell's level for the countdown (level x 3 steps). A copy that uses
			# a scroll up (0x2A2A2 drops it) ends the walk with 0, so the countdown is 0 and wraps: 256 steps
			# (21:20) before the next copy, unless a spell still to memorize sets it (Combat Chat 38, Player
			# 37's p37b2: LIRA's nine marked spells took three rests, one used-up scroll each).
			var next := 0
			if not m.scribe_pending().is_empty():
				var n_items := m.items.size()
				var id := m.scribe_next()
				_held.append([m.name, "HAS SCRIBED", spells.name_of(id)])
				var pend := m.scribe_pending()
				if m.items.size() < n_items:
					pend.clear()
				if not pend.is_empty():
					next = spells.level(pend[0])
				elif not m.learning_spells().is_empty():
					next = spells.level(m.learning_spells()[0])
			else:
				var pending := m.learning_spells()
				if not pending.is_empty():
					var id: int = pending[0]
					var k := m.memorized.find(id + PartyMember.LEARNING)
					m.memorized[k] = id
					_held.append([m.name, "HAS MEMORIZED", spells.name_of(id)])
				pending = m.learning_spells()
				if not pending.is_empty():
					next = spells.level(pending[0])
			t = next * 3 if next > 0 else (256 if not (m.scribe_pending() + m.learning_spells()).is_empty() else 0)
		_learn_timer[m] = t
	_hour_steps += 1
	if _hour_steps >= 12:
		_hour_steps = 0
		for m in _party:
			if m.learn_hours > 0:
				m.learn_hours -= 1
				if m.learn_hours == 0:
					if _next_learn_steps(m) > 0:
						_learn_timer[m] = _next_learn_steps(m)


## 5-minute steps for the next spell to scribe, then to memorize (the study's end, GAME.OVR 0x249D3: the
## scroll walk asked first): 15 minutes a level.
func _next_learn_steps(m: PartyMember) -> int:
	var pending := m.scribe_pending()
	if pending.is_empty():
		pending = m.learning_spells()
	return spells.level(pending[0]) * 3 if not pending.is_empty() else 0


## A full day's rest: everyone alive gains 1 HP; the unconscious wake.
func _heal_day() -> void:
	for m in _party:
		if m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING] \
				and m.hp < m.hp_max and not SpecialAffects.diseased(m):
			m.hp += 1
			m.status = PartyMember.STATUS_OKAY
			if m.raw.size() > 0x10D:
				m.raw[0x10D] = 1     # (main chat 134, DOSBox: DIRTEN rested a day: OKAY, +0x10D set)
	# GAME.OVR 0x2463D: the line is printed (0x24699) before the any-healed test (0x246BD, which only redraws the
	# party list), so it shows every 24 hours rested (main chat 126, by the code), and waits (0x246D0).
	_say("THE WHOLE PARTY IS HEALED")
	_heal_note = true


# --- MAGIC ----------------------------------------------------------------------------------

## Death Knights' special spells (game.json "special_spells"; Combat 218 from Combat 217's rule, DOSBox lab combat216
## f/R0 BAND AIDA, combat217 f/sq5 BOO BEGONE): the gods' spells, START.EXE's class 2 at level 0 (101-107), known by the
## .WIZ's flag at known_at + id. MEMORIZE gives a slot per known one: its SPECIAL group lists the known ones not held
## (BAND AIDA knows 104, 105, 106 and holds 104 and 106: only BLESS), and '   SPECIAL : n' (START.EXE 0xE48E) below
## the cleric's counts shows the known less the held and picked, whenever one is known (BOO BEGONE knows and holds 102:
## no rows, '   SPECIAL : 0'; SIR LOIN knows none: no line). A pick takes one not held or picked. Not seen: the pick's
## page, the rest's time for level 0.
## MEMORIZE's list: the known spells up to the caster's top level, then the special ones known and not held or picked.
func _memorize_ids(m: PartyMember) -> Array:
	var ids := []
	# Pools (game.json menus memorize_by_slots; Combat 242, DOSBox lab combat242 p6/k02: TOMAS's grimoire ends at SLAY
	# LIVING, though his record knows FIRE TOUCH, a magic-user's 5th, at 0xB3 + 117; Talonius' Pools magic.pas
	# GenerateSpellList, read only): a known spell is listed only where the member has slots at its class and level.
	var by_slots := bool(GameData.game().get("menus", {}).get("memorize_by_slots", false))
	for id in range(1, SpellTable.named_count() + 1):
		# Pools' druid spells (class 3; Combat 244) are listed as the cleric's and magic-user's are, where the game
		# names a druid list (PartyMember.slot_classes).
		if m.knows(id) and spells.spell_class(id) in PartyMember.slot_classes() and spells.level(id) <= m.top_level() \
				and (not by_slots or m.slots(spells.spell_class(id), spells.level(id)) > 0):
			ids.append(id)
	for id in _specials_known(m):
		if not _special_held(m, id, true):
			ids.append(id)
	return ids


func _special_cfg() -> Dictionary:
	return GameData.game().get("special_spells", {})


func _is_special(id: int) -> bool:
	return not _special_cfg().is_empty() and spells != null and spells.spell_class(id) == int(_special_cfg().get("class", 2)) \
			and spells.level(id) == 0


func _specials_known(m: PartyMember) -> Array:
	var out := []
	if _special_cfg().is_empty() or m == null:
		return out
	# Champions (Combat 281; main 359's klab tr359/cm359_o7: BAND AIDA knows 104-106 in the record's known bytes
	# (game.json spells_known 0x63), holds 104 and 106: SPECIAL BLESS): no .WIZ, the game record's flags (knows()).
	var wiz := GameData.game().has("spells_file")
	var w: PackedByteArray = m.get_meta("spells_file", PackedByteArray())
	var at := String(GameData.game().get("spells_file", {}).get("known_at", "0x49")).hex_to_int()
	for id in range(int(_special_cfg().get("first", 101)), int(_special_cfg().get("last", 107)) + 1):
		var known := (at + id < w.size() and w[at + id] != 0) if wiz else m.knows(id)
		if known and _is_special(id):
			out.append(id)
	return out


## Held (and with `picked` also being memorized) by `m`.
func _special_held(m: PartyMember, id: int, picked: bool) -> bool:
	for s in m.memorized:
		if s == id or (picked and s == id + PartyMember.LEARNING):
			return true
	return false


func _specials_left(m: PartyMember) -> int:
	var n := 0
	for id in _specials_known(m):
		if not _special_held(m, id, true):
			n += 1
	return n


func _who() -> PartyMember:
	return _party[_sel]


## Builds a spell list by level: rows [text, id] with headings as [text, 0].
func _build_list(ids: Array, mark: String = "") -> void:
	_list = []
	if _list_kind == "scribe" and mark == "":
		# SPELLS ON SCROLLS: the scrolls' record order (each scroll's bytes 60-62 in turn), a level heading
		# wherever the level changes, as CAST's (main chat 76, DOSBox: a scroll 20, 17 lists SHOCKING GRASP above
		# PROTECTION FROM GOOD; 17, 34, 20 shows 1ST / 2ND / 1ST; ours sorted by spell number). Each row keeps
		# its place in _scrolls (row[2]): two scrolls with one spell are two rows.
		var lv := -1
		for k in ids.size():
			var l := spells.level(ids[k])
			if l != lv:
				_list.append([CharacterSheet.level_word(l), 0])
				lv = l
			_list.append([spells.name_of(ids[k]), ids[k], k])
		_top = 0
		_cursor = -1
		for i in mini(_list.size(), _page_rows()):
			if _list[i][1] != 0:
				_cursor = i
		return
	if _list_kind == "cast" and mark == "":
		# SPELLS IN MEMORY: in the record's own order, a level heading wherever the level changes (Combat
		# Chat 18, DOSBox: ELWEN's record CLW CLW BLESS SLEEP / KNOCK STINKING CLOUD / SLEEP MAGIC MISSILE /
		# HOLD PERSON x3 / BLESS BLESS / HOLD PERSON listed so, six headings; ours sorted them by level).
		# The record's bytes 0x17-0x2B upwards: ours' `memorized` holds them from 0x2B down, so backwards.
		var last := -1
		var up := ids.duplicate()
		up.reverse()
		if GameData.game().get("spell_list_counts", false):
			_list = CharacterSheet.counted_rows(spells, up)
			up = []
		for id in up:
			var l := spells.level(id)
			if l != last:
				_list.append([CharacterSheet.level_word(l), 0])
				last = l
			_list.append([spells.name_of(id), id])
		_top = 0
		_cursor = -1
		for i in mini(_list.size(), _page_rows()):
			if _list[i][1] != 0:
				_cursor = i
		return
	if mark != "" and GameData.game().get("spell_list_counts", false):
		# Curse's pending list (SPELLS TO MEMORIZE): each spell once with its count, " *BLESS (6)" (Talonius' Curse
		# magic.pas AddSpellToList, read only; DOSBox, main chat 205, lab data/c205/p169: TOMAS's 6 6 3 2 1 picks on
		# one page). Pool's lists each copy.
		var sorted := ids.duplicate()
		sorted.sort()
		for row in CharacterSheet.counted_rows(spells, sorted):
			_list.append([(mark + row[0]) if row[1] != 0 else row[0], row[1]])
		_top = 0
		_cursor = -1
		for i in mini(_list.size(), _page_rows()):
			if _list[i][1] != 0:
				_cursor = i
		return
	var by_level := {}
	for id in ids:
		by_level.get_or_add(spells.level(id), []).append(id)
	var levels := by_level.keys()
	levels.sort()
	for l in levels:
		_list.append([CharacterSheet.level_word(l), 0])
		by_level[l].sort()       # lab: the spells in memory by spell number, cleric first
		for id in by_level[l]:
			_list.append([mark + spells.name_of(id), id])
	# The original starts on the last spell of the first page.
	_top = 0
	_cursor = -1
	for i in mini(_list.size(), _page_rows()):
		if _list[i][1] != 0:
			_cursor = i


func _open_list(kind: String) -> void:
	var m := _who()
	var ids: Array = []
	# CAST inside the anti-magic shell (GAME.OVR 0x17BA8-0x17BCD, checked before the member's
	# condition, CAST only): "<NAME>" / "CANNOT CAST SPELLS IN THIS AREA", the same display.
	if kind == "cast" and anti_magic:
		_note_name(m.name, "CANNOT CAST SPELLS IN THIS AREA")
		return
	# Someone not fit to act (GAME.OVR 0x17B9D, the same check for all three): "<NAME>" / "IS IN
	# NO CONDITION TO CAST ANY SPELLS" (MEMORIZE SPELLS, SCRIBE ANY SCROLLS).
	if m.status != PartyMember.STATUS_OKAY:
		_note_name(m.name, "IS IN NO CONDITION TO " + {"cast": "CAST ANY SPELLS", "memorize": "MEMORIZE SPELLS",
			"scribe": "SCRIBE ANY SCROLLS"}.get(kind, "CAST ANY SPELLS"))
		return
	match kind:
		"memorize":
			# A character who can't memorize: nothing happens (lab: a fighter).
			if m.status != PartyMember.STATUS_OKAY or not m.has_slots():
				return
			if m.learning_spells().is_empty():
				Rememorize.hold(m)     # main chat 356's request: a NO puts the QoL's plan back
			if bool(GameData.game().get("menus", {}).get("memorize_keep", false)) and not m.learning_spells().is_empty():
				_list_kind = "memorize"
				_pending_first = true
				_open_pending()
				return
			ids = _memorize_ids(m)
		"cast":
			if m.status != PartyMember.STATUS_OKAY:
				return
			ids = m.ready_spells()
			if ids.is_empty():
				_note_name(m.name, "HAS NO SPELLS MEMORIZED")
				return
		"scribe":
			if m.status != PartyMember.STATUS_OKAY:
				return
			_scrolls = m.scribable(spells)
			for row in _scrolls:
				ids.append(row[2])
			if ids.is_empty():
				if GameData.game().get("menus", {}).get("scribe_none_note", true) == false:
					# Champions (main chat 362, DOSBox klab tr362 se362 / sf362): the box empties, no note.
					_lines = []
					_refresh()
					return
				_note_name(m.name, "HAS NO COPYABLE SCROLLS")     # lab, chat 22 (GAME.OVR 0x18447)
				return
	if ids.is_empty():
		return        # lab: SCRIBE with no scrolls, nothing happens
	_list_kind = kind
	_build_list(ids)
	_lines = []
	_mode = "list"
	_pick = 0
	_refresh()


func _open_pending() -> void:
	_mode = "pending"     # first: the page's rows go by it (_page_rows)
	if _memorize_keep():
		EclVM.menu_hl = 0     # KEEP lit (f/T0, U1)
	_build_list(_who().scribe_pending() if _list_kind == "scribe" else _who().learning_spells(), "*")
	_refresh()


## NEXT / PREV as the shop's list (Combat Chat 15) and the original's (Combat Chat 16, Player 15's p13a1 at the
## inn: ELWEN with BLESS lit on row 1, NEXT, nine Ends light SLEEP): the last page shows the list's last rows
## (overlapping the one before) and the light keeps its screen row; on a level's heading NEXT goes on to the spell
## below it and PREV back to the spell above it (chat 83, DOSBox: ELWEN's ANIMATE DEAD, PREV: the light on SLEEP
## above "2ND LEVEL"; CEDRIC's CAUSE BLINDNESS, PREV: RESIST COLD above it; p36h1's 7:17 MEMORIZE).
func _turn_page(step: int) -> void:
	var rows := _page_rows()
	var row := _cursor - _top
	if step > 0:
		_top = mini(_top + rows, maxi(_list.size() - rows, 0))
	else:
		_top = maxi(_top - rows, 0)
	_cursor = clampi(_top + row, 0, maxi(_list.size() - 1, 0))
	if not _list.is_empty() and _list[_cursor][1] == 0:
		var i := _cursor
		while i >= 0 and i < _list.size() and _list[i][1] == 0:
			i += 1 if step > 0 else -1
		if i < 0 or i >= _list.size():
			i = _cursor
			while i < _list.size() - 1 and _list[i][1] == 0:
				i += 1
		_cursor = i
	_refresh()


func _move_cursor(d: int) -> void:
	if _list.is_empty():
		return
	# Home / End move the light on the page and wrap on it, never scrolling (the list routine 0x2D594; main chat 156,
	# DOSBox: CEDRIC's MEMORIZE, End on FIND TRAPS, the page's last line, lights BLESS, its first; Home there FIND
	# TRAPS again; the headings are skipped). Check 587.
	var lo := clampi(_top, 0, _list.size() - 1)
	var n := mini(_top + _page_rows(), _list.size()) - lo
	var i := clampi(_cursor, lo, lo + n - 1)
	for k in n:
		i = lo + posmod(i - lo + d, n)
		if _list[i][1] != 0:
			_cursor = i
			break
	_refresh()


func _choose() -> void:
	if _cursor < 0 or _cursor >= _list.size() or _list[_cursor][1] == 0:
		return
	var id: int = _list[_cursor][1]
	var m := _who()
	if _list_kind == "memorize":
		if _is_special(id):
			if _specials_left(m) > 0 and not _special_held(m, id, true):
				m.memorized.append(id + PartyMember.LEARNING)
				m.sort_memorized()
				# The list is built again without the pick, the light kept on its row (DOSBox, Combat 218: BAND
				# AIDA's SPECIAL BLESS on row 1 taken: 1ST LEVEL's BLESS lit, '   SPECIAL : 0'; lab combat218 f/S11, S12).
				var keep := _cursor
				_build_list(_memorize_ids(m))
				_cursor = clampi(keep, 0, maxi(_list.size() - 1, 0))
				while _cursor < _list.size() - 1 and _list[_cursor][1] == 0:
					_cursor += 1
			_refresh()
			return
		if m.slots_left(spells, spells.spell_class(id), spells.level(id)) > 0:
			m.memorized.append(id + PartyMember.LEARNING)
			m.sort_memorized()     # GAME.OVR 0x1827E
			Rememorize.note_pick(m, spells)
		_refresh()
	elif _list_kind == "scribe":
		# Marks the scroll spell to be scribed while resting ("*"), or says why not on row 24
		# for a moment (lab, chat 22; GAME.OVR 0x1838D): already known, already marked, or a
		# level the magic-user can't learn yet.
		var row: Array = _scrolls[_list[_cursor][2]]
		var why := m.scribe_refusal(spells, row)
		if why != "":
			_note_24(why)
		else:
			PartyMember.mark_scroll(row)
			_note.text = "%s WILL BE SCRIBED" % spells.name_of(id).to_upper()
		_refresh()
	elif _list_kind == "cast":
		_cast_id = id
		_caster = m
		if not SpellCaster.castable_outside(spells, id):
			_mode = "ask"
			_pick = 0                # lab: YES lit
			_say_lines([["", GameScreen.GREEN], ["", GameScreen.GREEN], [spells.name_of(id), GameScreen.GREEN],
				["IS A COMBAT-ONLY SPELL...", GameScreen.GREEN]])
			_refresh()
		elif SpellCaster.needs_member(spells, id):
			_mode = "whom"
			_whom_off = 0
			_pick = 0
			if _last_target != null and _party.has(_last_target):
				_sel = _party.find(_last_target)
			_lines = []
			_refresh()
		else:
			_cast(null)


## CAST SPELL ON WHOM's light (main chat 93): 0 on _sel; -1 no one (after Esc); -2 past the party's end (bug 19).
var _whom_off := 0


## A camp cast's page (CASTS / the spell, each target's line, the line under CAST SPELL ON WHOM, HAS NO SPELLS MEMORIZED):
## one PauseOnly, game speed x 100 ms (game.json cast_page_s 0.1), at P104's speed 4: 0.4 s. Champions seen (main chat
## 364, DOSBox klab: about 0.45 s a page at speed 4, tr363/rn363_b, 0.95 s at speed 9, tr364/rn364_s9; main chat 365, the
## line under CAST SPELL ON WHOM, tr365/me365_b_1). Silver, Curse and Pools by the Lead's ruling (2027-01-02 05:06, main
## 364's request, option (b)): their reconstructions' PauseOnly (Talonius' magic.pas PrintCastSpellMsg and charhlp.pas
## PrintCreatureMessage, read only); the Silver and Pools films run faster (known-differences). Pool's (speed + 1) / 5 s,
## 1 s, otherwise.
func _cast_page_hold() -> float:
	var page_s := float(GameData.game().get("cast_page_s", 0.0))
	return TEXT_SPEED * page_s + 0.001 if page_s > 0.0 else text_scale()


func _cast(target: PartyMember) -> void:
	_held_key.clear()
	var on_member := _mode == "whom"
	if on_member:
		_last_target = target
	var lines := SpellCaster.cast_outside(spells, _caster, _cast_id, _party, target, _rng2)
	_sel = maxi(_party.find(_caster), 0)
	if on_member and lines.size() <= 1:
		# A spell that says nothing (Cure Disease on the healthy, CLW at full HP): no line, straight back to the
		# spell list (main chat 75, DOSBox: dumped 0.15 s after SELECT).
		_back_to_list()
		return
	var hold := _cast_page_hold()
	if on_member:
		# The result on the adventure screen, under CAST SPELL ON WHOM.
		# Keys wait while it shows ("shown": no menu items), or a second SELECT casts again.
		# Champions keeps the target lit under its line (game.json menus cast_result_lights_target; main chat 365, DOSBox
		# klab tr365/me365_b_0, b_1: MOONSHINE's ENLARGE on LUNA TICK, LUNA TICK / IS STRONGER with LUNA TICK lit), Silver
		# too, through HAS NO SPELLS MEMORIZED after it (olab c365/st310/pe365 b34_0, b34_1: ALWYN's PROTECTION FROM EVIL on
		# TOMAS, TOMAS lit; the MAGIC menu lights ALWYN again, b34_4); _back_to_list lights the caster. Pool's lights the
		# caster at once.
		if bool(GameData.game().get("menus", {}).get("cast_result_lights_target", false)) and _party.has(target):
			_sel = _party.find(target)
		if lines.size() > 0:
			_say(lines[lines.size() - 1])
		_mode = "shown"
		_refresh()
		await SafeWait.secs(self, hold)     # P104: speed 4's pace
		if not visible or _mode != "shown":
			_sel = maxi(_party.find(_caster), 0)
			return
	else:
		# On the list page: "<NAME> CASTS" / "<SPELL>", then each target's line in turn.
		_mode = "casting"
		for k in lines.size():
			if k == 0:
				_say_lines([["", GameScreen.GREEN], ["", GameScreen.GREEN], [_caster.name + " CASTS", GameScreen.GREEN],
					[spells.name_of(_cast_id), GameScreen.GREEN]])
			else:
				_say(lines[k])
			_refresh()
			await SafeWait.secs(self, hold)     # P104: speed 4's pace
			if not visible or _mode != "casting":
				return
		if _cast_id == int(GameData.game().get("fire_shield_id", -1)):
			_flame_ask()
			return
	await _back_to_list()
	_hand_on()


## Curse's Fire Shield cast in camp (Talonius' Curse magic.pas SpellFireShield, read only; main chat 216's request): after
## "<NAME> CASTS" / "FIRE SHIELD" the message rows clear and row 24 asks FLAME TYPE: HOT COLD, HOT lit; HOT adds effect 50
## with "<NAME>" / "IS PROTECTED" (rows 18-19, the question kept on row 24) and 143, COLD 54 and 143 with no line, each for
## the spell's duration and strength 0; any other key asks ABORT SPELL? YES NO (NO lit; YES: the spell is spent, NO: asked
## again). DOSBox, Combat Chat 125 (combat119's fs_save, NESSA at magic-user 10, ENCAMP, MAGIC, CAST, FIRE SHIELD, H):
## those screens in that order; the camp save's .FX: 50 for 12 strength 0, 143 for 12. Ours spent it and added nothing.
func _flame_ask() -> void:
	_lines = []
	_mode = "flame"
	_pick = 0
	_refresh()


func _flame(hot: bool) -> void:
	var lvl := _caster.caster_level(spells, _cast_id)
	var minutes := SpellCaster.special_duration(spells, _cast_id, lvl, _rng2, false)
	SpellCaster.add_spell_affect(_caster, SpecialAffects.CURSE_HOT_SHIELD if hot else SpecialAffects.CURSE_COLD_SHIELD,
		_cast_id, minutes, 0)
	SpellCaster.add_spell_affect(_caster, SpecialAffects.zap_id(), _cast_id, minutes, 0)
	if hot:
		_mode = "flame_said"
		_say_name(_caster.name, "IS PROTECTED")
		_refresh()
		await SafeWait.secs(self, 1.0 * (TEXT_SPEED + 1) / 5.0)     # P104: speed 4's pace
		if not visible or _mode != "flame_said":
			return
	await _back_to_list()
	_hand_on()


var _held_key := KeyBurst.new()   # the keys typed during a spell's text (the get-key's burst rule: main chat 127)


## The key typed during a spell's text goes to the menu after it.
func _hand_on() -> void:
	var ev := _held_key.take()
	if ev != null and visible:
		_unhandled_input(ev)


## After a cast or LOSE IT?: the spell list again, or out of it when nothing is left.
func _back_to_list() -> void:
	_lines = []
	if _caster.ready_spells().is_empty():
		# The CAST loop (GAME.OVR 0x17CF7) builds the list again after every cast or LOSE IT?; with nothing left it
		# says "<NAME>" / "HAS NO SPELLS MEMORIZED" over the screen as it stands, row 24 kept, then the MAGIC menu or
		# the walking screen (Combat Chat 62, DOSBox: BAKSHI's last spell READ MAGIC on the list page, CURE LIGHT WOUNDS
		# under CAST SPELL ON WHOM, MAGIC MISSILE's LOSE IT? YES; the adventure menu's CAST the same). Ours went
		# straight on.
		_none_left = true
		_say_name(_caster.name, "HAS NO SPELLS MEMORIZED")
		_refresh()
		await SafeWait.secs(self, _cast_page_hold())     # P104
		_none_left = false
		_sel = maxi(_party.find(_caster), 0)     # a target lit through the page (cast_result_lights_target) gives way
		if not visible:
			return
		_lines = []
		_plain_rope = false
		if _walk:
			_close_walk()
		else:
			_magic_menu()
		_hand_on()
	else:
		_sel = maxi(_party.find(_caster), 0)
		# The list is built again: the first page, its last spell lit (Combat Chat 18, DOSBox: after a cure
		# cast from the second row, after Bless, after LOSE IT? NO; ours kept the light where it was).
		# Curse keeps the list's light where it was (game.json cast_keeps_light; main chat 212, DOSBox check 826: ALWYN's
		# CURE SERIOUS WOUNDS cast from the fourth level's row, the light still on it; with the level's last copy cast,
		# the same row lights SLAY LIVING below: Talonius' Curse camp.pas NoncombatCastMenu, read only).
		var top := _top
		var at := _cursor
		_build_list(_caster.ready_spells())
		if GameData.game().get("cast_keeps_light", false) and at >= 0 and not _list.is_empty():
			_top = top
			_cursor = clampi(at, 0, _list.size() - 1)
			# A kept row that is now a level's heading (the level's last spell cast) moves the light UP, wrapping to the
			# page's bottom row, as the menu's opening step does (Talonius' Curse and Silver Blades menucore.pas
			# MenuVertical: Inc then MoveLine up, SkipLabels; read only). DOSBox, Combat Chat 183 (Silver, save J's camp,
			# TOMAS's last RESIST FIRE cast from row 10, the second level's last): HOLD PERSON (5) lit, the row above;
			# ours lit DISPEL MAGIC below.
			var rows := _page_rows()
			var steps := 0
			while steps < rows and _list[_cursor][1] == 0:
				steps += 1
				_cursor -= 1
				if _cursor < top:
					_cursor = top + rows - 1
				if _cursor > _list.size() - 1:
					_cursor = _list.size() - 1
			_top = clampi(_top, maxi(_cursor - _page_rows() + 1, 0), _cursor)
		_mode = "list"
		_pick = 0
		_refresh()


var _none_left := false   # HAS NO SPELLS MEMORIZED after the last spell: keys wait (as during a spell's text)
var _row24 := ""     # a refusal shown on row 24 for a moment, in place of the menu


func _note_24(text: String) -> void:
	_row24 = text
	_refresh()
	await SafeWait.secs(self, 1.0 * text_scale())     # P104
	if _row24 == text:
		_row24 = ""
		_refresh()


## Whether the scroll spell at this place in _scrolls is marked for SCRIBE.
func _marked(k: int) -> bool:
	return PartyMember.scroll_byte(_scrolls[k]) > 0x80


## "<NAME>" / message for a moment, the menu as it was (lab: HAS NO SPELLS MEMORIZED).
func _note_name(name: String, message: String) -> void:
	_say_name(name, message)
	_refresh()
	await SafeWait.secs(self, 1.0 * text_scale())     # P104
	if not visible or _lines.size() < 3 or _lines[2][0] != message:
		return
	_lines = []
	_plain_rope = false
	if _walk and _mode == "walk":
		_close_walk()
	else:
		_refresh()


func _leave_list() -> void:
	if _walk and _list_kind == "cast":
		_close_walk()
		return
	if _list_kind == "scribe" and not _who().scribe_pending().is_empty():
		_open_pending()
		return
	if _list_kind == "memorize" and not _who().learning_spells().is_empty():
		_open_pending()
		return
	if _starting:
		_next_starter()
		return
	_pick = _list_menu().size() - 1
	_magic_menu()


func _pick_member(d: int) -> void:
	if _party.is_empty():
		return
	if _mode == "order" and _ordering >= 0:
		# The selected member moves with the cursor; Home on the first puts him last and End on the last first (GAME.OVR's
		# ORDER moves wrap: main chat 161, DOSBox at 6:1's camp, check 609; Talonius' Pool v1.3, camp.pas, led there).
		var to := posmod(_sel + d, _party.size())
		if to != _sel:
			var m: PartyMember = _party[_sel]
			_party.remove_at(_sel)
			_party.insert(to, m)
			_sel = to
		_refresh()
		return
	_sel = (_sel + d + _party.size()) % _party.size()
	_refresh()


# --- Keys -----------------------------------------------------------------------------------

func _items() -> Array:
	match _mode:
		"camp": return _camp_menu()
		"save": return SAVE_LETTERS
		"rest": return _rest_table().map(func(it): return it[0])
		"magic": return _magic_items()
		"list": return _list_menu()
		"pending": return _pending_menu()
		"display": return _display_menu()
		"confirm", "drop", "drop_sure", "ask", "quit", "abort": return YES_NO
		"drop_pick": return ["SELECT"]
		"flame": return FLAME_MENU
		"whom": return _whom_words()
		"alter": return _alter_items()
		"level": return GameData.game().get("difficulty", {}).get("menu", [])
		"order": return ["PLACE" if _ordering >= 0 else "SELECT", "EXIT"]
		"speed": return _speed_menu()
		"pics": return _pics_items().map(func(w: String) -> String: return w.split(" ")[0])
	return []


## The REST menu's words, columns and hot letters: Pool's REST_MENU, or the game's camp_rest.menu (main chat 217,
## DOSBox at Dagger Falls, check 845's start: Curse's REST DAYS HOURS MINS ADD SUBTRACT EXIT, single spaces, hot keys
## R D H M A S E; Talonius' Curse gametime.pas CampRestMenu, read only). Ours had Pool's in Curse (D was DEC, A nothing).
func _rest_table() -> Array:
	var m: Array = GameData.game().get("camp_rest", {}).get("menu", [])
	return m if not m.is_empty() else REST_MENU


## A REST menu word's role (Pool's word): the fourth field of a camp_rest.menu entry.
func _rest_role(word: String) -> String:
	for it in _rest_table():
		if it[0] == word:
			return String(it[3]) if it.size() > 3 else word
	return word


func _hot(item: String) -> int:
	if _mode == "rest":
		for it in _rest_table():
			if it[0] == item:
				return String(it[0]).unicode_at(it[2])
	return item.unicode_at(0)


## The extended keys (other than the arrows, PgUp / PgDn and the keypad's digits, taken below) the camp's menus hand to
## the member step, which lights the first member (main chat 161; main.gd's _ext_first_member_key, the walking screen's).
static func _ext_first_member_key(ev: InputEventKey) -> bool:
	var k := ev.keycode
	var plain := not (ev.shift_pressed or ev.ctrl_pressed or ev.alt_pressed)
	if k >= KEY_F1 and k <= KEY_F10:
		return not (plain and k in [KEY_F2, KEY_F3])
	if plain:
		return k in [KEY_INSERT, KEY_DELETE]
	if ev.alt_pressed and not ev.ctrl_pressed:
		return KeyBurst.ALT_SCANS.has(k) or (k >= KEY_0 and k <= KEY_9)
	if ev.ctrl_pressed and not ev.alt_pressed:
		return k in [KEY_LEFT, KEY_RIGHT, KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN]
	return false


## Silver Blades' camp menus step the lit member on Up / Down (game.json menus camp_member_arrows; Combat 179).
static func _member_arrows() -> bool:
	return bool(GameData.game().get("menus", {}).get("camp_member_arrows", false))


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or not event is InputEventKey or _sheet.visible \
			or (_icon_editor != null and _icon_editor.visible):
		return
	if event is InputEventKey and (_mode in ["camp", "magic", "alter"] or (_mode == "order" and _ordering < 0)) \
			and not _interrupting and not _resting \
			and _ext_first_member_key(event as InputEventKey):
		# Main chat 161 (DOSBox at 6:1's camp, End End then the key): Ins, Del, F1-F10 (with or without Shift, Ctrl or
		# Alt), Alt with a letter or digit and Ctrl with Left, Right, Home, End, PgUp or PgDn light the first member, as
		# the arrows do (below); Ctrl+A does nothing. Ours' F2 / F3 (QUICK SAVE / LOAD) kept. Check 608.
		get_viewport().set_input_as_handled()
		if not _party.is_empty() and _sel != 0:
			_sel = 0
			_refresh()
		return
	if event is InputEventKey:
		var dk := KeyBurst.menu_key(event as InputEventKey)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
	get_viewport().set_input_as_handled()
	var key := (event as InputEventKey).keycode
	if _interrupting:
		if not (event as InputEventKey).echo:
			_interrupt_keys.add(event as InputEventKey)
		return
	if _mode in ["shown", "casting", "flame_said", "fix_said"] or _none_left:
		# A spell's text waits with no key read (GAME.OVR 0x2A41B: game speed x 225 ms): a key typed meanwhile stays
		# buffered and the spell list after it takes the last one (main chat 126, DOSBox: check 173's start, CAST on
		# ARN, E typed during ARN / IS PROTECTED: the list took EXIT; ours dropped it).
		if not (event as InputEventKey).echo:
			_held_key.add(event as InputEventKey)
		return
	if _resting and _mode == "stop_ask":
		if key == KEY_Y:
			_mode = "rest"
			EclVM.menu_hl = 0
			_stop_rest()
		elif key == KEY_N:
			_mode = "rest"
			_refresh()
			_rest_go()
		return
	if _resting:
		# Any key, Escape too, waits in the buffer: the next step asks STOP RESTING? (main chat 126, DOSBox: x typed
		# 0.3 s in, the question; ours stopped at once on Escape and ignored the others).
		if not (event as InputEventKey).echo:
			_rest_key = true
		return
	var items := _items()
	if items.is_empty():
		return
	# Digits as the keypad's keys at REST, the spell lists, WHOM and ORDER (KeyBurst.ext_digit; main chat 157).
	if _mode in ["rest", "list", "pending", "whom", "order", "display", "speed"]:
		event = KeyBurst.ext_digit(event as InputEventKey)
		key = (event as InputEventKey).keycode
	var up := key in [KEY_HOME, KEY_KP_7, KEY_UP]
	var down := key in [KEY_END, KEY_KP_1, KEY_DOWN]
	if _mode == "rest":
		# REST's menu: Up / Down (8 / 2) are INC / DEC; Home, End (7 / 1), PgUp and PgDn change nothing (main chat 157,
		# DOSBox at 3:0's inn from check 391's start: Up, Up, Home, 4, 8, 6, End rested 1:10; ours took Home as INC
		# and End as DEC). Left / Right (4 / 6) pick the field, below.
		up = key in [KEY_UP, KEY_KP_8]
		down = key in [KEY_DOWN, KEY_KP_2]
		if key in [KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN]:
			return
	if _mode == "display" and _display_list() and bool(GameData.game().get("menus", {}).get("display_list_arrows", false)):
		# Champions' DISPLAY list moves its light on Down / Up; Home and End do nothing (game.json menus
		# display_list_arrows; main chat 359, DOSBox klab tr359/cd359 o4-o7: End, End, Home left the lit blank at 1,4,
		# Down lit SIR LOIN's line; as its item list, Curse's opposite).
		up = key in [KEY_UP, KEY_KP_8]
		down = key in [KEY_DOWN, KEY_KP_2]
		if key in [KEY_HOME, KEY_END]:
			return
	elif _mode == "display" and _display_list():
		# Curse's DISPLAY moves its light on Home / End (7 / 1) only: the arrows (8 / 2) do nothing (main chat 211,
		# DOSBox: Curse's DISPLAY; the list routine takes Home, End, PgUp, PgDn only: Talonius' Curse menucore.pas
		# MenuVertical, read only). The spell lists do the same in both games (DOSBox: Pool's ELWEN's MEMORIZE from
		# check 311's start; Curse's FAELAR's SCRIBE) but ours keeps the arrows there until the Lead's answer
		# (board, main chat 211's 05:34 question).
		up = key in [KEY_HOME, KEY_KP_7]
		down = key in [KEY_END, KEY_KP_1]
		if key in [KEY_UP, KEY_DOWN, KEY_KP_8, KEY_KP_2]:
			return
	if _mode == "speed" and key in [KEY_UP, KEY_KP_8, KEY_DOWN, KEY_KP_2]:
		# GAME SPEED: Up (8) is SLOWER and Down (2) FASTER where the menu offers them (main chat 157, DOSBox at 3:0's
		# camp, ALTER SPEED from 0: Up 1, Down 0, 8 1, 2 0; Home, End, 7, 1, 4, 6 nothing). Ours took neither.
		var w := "SLOWER" if key in [KEY_UP, KEY_KP_8] else "FASTER"
		if w in items:
			_act(w)
		return
	if _member_arrows() and (_mode in ["camp", "magic", "alter"] or _mode == "order"):
		# Silver Blades (game.json menus camp_member_arrows; Talonius' Silver Blades viewchar.pas SelectPrevNextChar and
		# camp.pas PartyOrderMenu, read only): Up / Down (8 / 2) light the previous / next member, wrapping; Left / Right
		# (4 / 6) move the menu's light, wrapping; every other extended key lights the first member. At ORDER's PLACE
		# Up / Down move the selected member (wrapping) and the other extended keys do nothing. Combat 179, DOSBox
		# (combat177/olab, save J's camp, frames op/cv1-26, op/co1-11): Down x6 GARRET .. NESSA, GARRET; Up NESSA; End,
		# Home, PgDn, 7 the first; 8 / 2 as Up / Down; 6 lit VIEW, 4 SAVE; Enter on the lit VIEW opened it; ORDER SELECT
		# Down / Up stepped, PLACE Up moved GARRET from first to last, Home did nothing.
		var a_up := key in [KEY_UP, KEY_KP_8, KEY_8]
		var a_down := key in [KEY_DOWN, KEY_KP_2, KEY_2]
		var placing := _mode == "order" and _ordering >= 0
		if a_up or a_down:
			_pick_member(-1 if a_up else 1)
			return
		if key in [KEY_LEFT, KEY_RIGHT, KEY_KP_4, KEY_KP_6, KEY_4, KEY_6]:
			var d := 1 if key in [KEY_RIGHT, KEY_KP_6, KEY_6] else -1
			_pick = (_pick + d + items.size()) % items.size()
			_refresh()
			return
		if key in [KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN, KEY_1, KEY_3, KEY_5, KEY_7, KEY_9, KEY_KP_1, KEY_KP_3,
				KEY_KP_5, KEY_KP_7, KEY_KP_9]:
			if not placing and not _party.is_empty() and _sel != 0:
				_sel = 0
				_refresh()
			return
		up = false
		down = false
	elif _mode in ["camp", "magic", "alter"]:
		# Combat Chat 57 (DOSBox at 3:11's camp, check 103's start; main chat 123's request): these menus move the lit
		# member on Home / End and on 7 / 1 (GAME.OVR 0x2CF60 makes the digits the keypad's keys); every other
		# extended key (the arrows, Left / Right, PgUp / PgDn, the digits 2-6, 8, 9) lights the first member;
		# letters off the menu and Enter do nothing.
		up = key in [KEY_HOME, KEY_KP_7, KEY_7]
		down = key in [KEY_END, KEY_KP_1, KEY_1]
		if key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_PAGEUP, KEY_PAGEDOWN, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6,
				KEY_8, KEY_9, KEY_KP_2, KEY_KP_3, KEY_KP_4, KEY_KP_5, KEY_KP_6, KEY_KP_8, KEY_KP_9]:
			if not _party.is_empty() and _sel != 0:
				_sel = 0
				_refresh()
			return
	if _mode == "order" and not _member_arrows():
		# ORDER as the camp's menus (main chat 161, DOSBox at 6:1's camp: End End then Down, Up, Left, Right, Del or F1
		# at SELECT EXIT lit the first member; at PLACE EXIT Up, Down and Left did nothing and moved no light): Home / End
		# (7 / 1) move the member or the selection; every other extended key lights the first member before SELECT and
		# does nothing at PLACE. Ours moved on Up / Down and moved the menu's light on Left / Right.
		up = key in [KEY_HOME, KEY_KP_7, KEY_7]
		down = key in [KEY_END, KEY_KP_1, KEY_1]
		if key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_PAGEUP, KEY_PAGEDOWN, KEY_5, KEY_KP_2, KEY_KP_3, KEY_KP_4,
				KEY_KP_5, KEY_KP_6, KEY_KP_8, KEY_KP_9]:
			if _ordering < 0 and not _party.is_empty() and _sel != 0:
				_sel = 0
				_refresh()
			return
	if up or down:
		var step := 1 if down else -1
		if _mode == "rest":
			# The light stays where it is: Up / Down come back from the menu routine as scan codes and REST's loop
			# maps them to I / D itself (GAME.OVR 0x24546; main chat 159, DOSBox: MINS stayed lit; ours lit INC / DEC).
			_change(1 if up else -1)
		elif _mode in ["list", "pending"]:
			_move_cursor(step)
		elif _mode == "display" and _display_list():
			_display_move(down)
		elif _mode == "whom" and _whom_off != 0:
			# From no one (after Esc): Home lights the last member, End no one past the party's end (bug 19; with
			# the bugs off the first member); Home from past the end no one again (main chat 93, as TRADE's, chat 92).
			if up:
				if _whom_off == -1:
					_sel = _party.size() - 1
					_whom_off = 0
				else:
					_whom_off = -1
			elif _whom_off == -1:
				if OriginalBugs.on():
					_whom_off = -2
				else:
					_sel = 0
					_whom_off = 0
			_refresh()
		elif _mode in ["camp", "magic", "whom", "alter", "order"]:
			_pick_member(step)
		return
	# CAST SPELL ON WHOM: Esc takes the light off the party and the question stays (main chat 93, DOSBox: check
	# 142's camp, CEDRIC's CURE LIGHT WOUNDS; as TRADE's member lists). Check 315.
	if _mode == "whom" and key == KEY_ESCAPE:
		if _whom_select_only():
			# Death Knights: Esc backs out to the spell list, the spell kept, as Pool's EXIT (DOSBox lab combat223 f/cw2,
			# cw3: BAND AIDA's CURE SERIOUS WOUNDS (2) lit again).
			_whom_off = 0
			_sel = maxi(_party.find(_caster), 0)
			_back_to_list()
			return
		_whom_off = -1
		_refresh()
		return
	# The camp's menu, MAGIC's and ALTER's take only their letters: Enter and Left / Right do nothing
	# there (main chat 89, DOSBox at 3:0, check 288; Q24 extended, as the temple's). REST's menu keeps them.
	if _mode in ["camp", "magic", "alter"] and key in [KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT] \
			and not _member_arrows():
		return     # Silver Blades: Enter takes the lit word (MenuHorizontal; DOSBox, Combat 179: Enter on VIEW opened it)
	# The spell lists (CHOOSE SPELL: MEMORIZE / SCRIBE / CAST ... NEXT PREV EXIT) keep their light on Left / Right and
	# page on PgDn / PgUp as NEXT / PREV where offered, the light staying on its word (main chat 92, DOSBox at 3:0's
	# camp: ELWEN's MEMORIZE, Enter after the pages memorized the lit spell; LIRA's SCRIBE; check 311).
	# Pools moves it, wrapping (game.json list_arrows_move; main chat 322, DOSBox pdlab g322 tyD k34-k35: NESSA's CAST
	# list, Right lit NEXT, then EXIT; Talonius' Pools menucore.pas MenuHorizontal MoveLeft / MoveRight, read only).
	if _mode == "list" and key in [KEY_LEFT, KEY_RIGHT] and not GameData.game().get("list_arrows_move", false):
		return
	if _mode in ["list", "display"] and key in [KEY_PAGEDOWN, KEY_PAGEUP]:
		var word := "NEXT" if key == KEY_PAGEDOWN else "PREV"
		if word in items:
			_act(word)
		return
	if key == KEY_COMMA or key == KEY_PERIOD:
		EclVM.menu_step(items.size(), -1 if key == KEY_COMMA else 1)     # 0x2CE93 / 0x2CEB7 (main chat 122)
		_refresh()
		return
	if key == KEY_LEFT or key == KEY_RIGHT:
		var d := 1 if key == KEY_RIGHT else -1
		if _mode == "rest":
			_field = (_field + d + 3) % 3      # lab: Left/Right pick the field
		else:
			_pick = (_pick + d + items.size()) % items.size()
		_refresh()
		return
	if _mode == "rest" and key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		# REST's loop (GAME.OVR 0x244FB-0x2461C) turns Enter into R whatever word is lit (0x2458C), and Escape (0)
		# ends it; neither moves the shared light (0x2CC8C), so the camp's or MAGIC's menu lights the word in the
		# same place (main chat 159, DOSBox at 3:0's camp from check 391's start: R lights MINS, Enter goes back to the
		# camp menu with REST lit; MAGIC's REST lights INC, Enter rests and MAGIC lights REST; Esc keeps REST lit).
		# Ours took Enter as the lit word: MINS, or INC from MAGIC (5 minutes more, no rest).
		# Death Knights (camp_rest enter_takes_lit; Combat 219, DOSBox lab combat219 f/t0, t1: the merchant's camp at
		# Vingaard 9,14, REST lit MINS, Enter kept the page, 00:00:00; Talonius' Pools gametime.pas CampRestMenu takes
		# the menu's lit index, read only): Enter takes the lit word. Ours rested 0 minutes and went back to the camp.
		if key == KEY_ESCAPE:
			_rest_leave()
		elif bool(GameData.game().get("camp_rest", {}).get("enter_takes_lit", false)) and _pick >= 0 and _pick < items.size():
			_act(items[_pick])
		else:
			_act("REST")
		return
	if _mode == "order" and key in [KEY_ENTER, KEY_KP_ENTER] \
			and not bool(GameData.game().get("menus", {}).get("order_enter_takes_lit", false)):
		# Pools (menus order_enter_takes_lit; main chat 358, pdlab g358/pd/po358_p163a_start k05-k06: PLACE EXIT with EXIT
		# lit, Enter: ALTER, the HAS BEEN SELECTED lines kept; Talonius' Pools camp.pas PartyOrderMenu, read only) takes
		# the lit word, so EXIT leaves from either stage.
		# ORDER's loop (GAME.OVR 0x19056) takes Enter as S / P whatever word is lit: SELECT or PLACE, the light kept
		# (main chat 159, DOSBox at 3:0's camp: ALTER ORDER '.' (EXIT lit) Enter: BROTHER SEAN HAS BEEN SELECTED, PLACE
		# EXIT with EXIT lit). Ours took EXIT.
		var keep := _pick
		_act(items[0])
		_pick = keep
		_refresh()
		return
	var choice := ""
	if key in [KEY_ENTER, KEY_KP_ENTER]:
		choice = items[EclVM.menu_lit(items.size())]
	elif key == KEY_ESCAPE:
		# Esc is EXIT where the menu has one; at a YES NO question it does nothing (main chat 95, DOSBox at 3:0: DROP
		# FROM PARTY?, QUIT TO DOS, LOSE IT?, MEMORIZE THESE SPELLS?; checks 322-324).
		choice = "EXIT" if "EXIT" in items else ""
		if _mode == "level" or _mode == "drop_pick":     # ALTER LEVEL: Esc leaves the level as it was (camp.pas CampDifficultyMenu)
			_alter_menu()
			return
		if _mode == "save":
			# Chat 88 (DOSBox): Esc at SAVE WHICH GAME saves nothing, then asks QUIT TO DOS with NO lit,
			# as after a save; NO comes back to the camp menu with VIEW lit.
			_mode = "quit"
			_pick = 1
			_refresh()
			return
	else:
		for it in items:
			if _hot(it) == key:
				choice = it
	if choice == "" and _mode == "flame":
		_mode = "abort"
		_pick = 1        # NO lit (MenuHorizontal's ABORT SPELL?, as the fight's: Combat Chat 123)
		_refresh()
		return
	if choice == "":
		return
	if key == KEY_ESCAPE and ((_mode in ["alter", "magic"] \
			and bool(GameData.game().get("menus", {}).get("esc_keeps_light", false))) or ((_mode in ["speed", "pics"] \
			or (_mode == "order" and _ordering < 0)) \
			and bool(GameData.game().get("menus", {}).get("alter_sub_esc_keeps_light", false)))):
		# ORDER's PARTY ORDER: SELECT EXIT too (main chat 358: Curse lab w358 o10-o12, Champions klab tr358 co358 o7-o9:
		# SELECT lit, Esc: ALTER with ORDER lit, then SAVE, then the walking menu's first word).
		# Curse's SPEED and PICS too (menus alter_sub_esc_keeps_light; main chat 356, DOSBox lab w356 d15, d19: FASTER
		# or PICS ON lit, Esc: ALTER with ORDER lit; d04: EXIT lit, Esc: SPEED); their EXIT keeps its index (Pool's).
		# Champions (game.json menus esc_keeps_light; Combat Chat 186, DOSBox, the Champions lab's save G at Throtl): Esc
		# from ALTER or MAGIC leaves the shared light where it was, so the camp's menu lights the word at that place:
		# ALTER opened on ORDER, Esc: SAVE lit (twice); SPEED lit, Esc: MAGIC; MAGIC's MEMORIZE lit, Esc: VIEW. Pool's
		# Esc is EXIT (its EXIT's place).
		var keep := _pick
		_act(choice)
		_pick = keep
		_refresh()
		return
	if key == KEY_ESCAPE and _mode == "list" and ((_walk and _list_kind == "cast" \
			and bool(GameData.game().get("menus", {}).get("walk_cast_esc_keeps_light", false))) \
			or (not _walk and _list_kind in ["cast", "memorize"] \
			and bool(GameData.game().get("menus", {}).get("list_esc_keeps_light", false)))):
		# Curse (game.json menus walk_cast_esc_keeps_light; main chat 355, DOSBox lab w355 p03-p04): Esc from the adventure
		# menu's CAST list (CHOOSE SPELL: CAST EXIT, CAST lit) leaves the light, so the walking menu lights AREA; ours lit
		# CAST (EXIT's place). list_esc_keeps_light (w355 n03-n06): from MAGIC's CAST and MEMORIZE lists Esc comes back
		# to MAGIC's menu with CAST lit; ours lit MEMORIZE / SCRIBE.
		var keep := _pick
		_act(choice)
		if _mode == "magic":      # _leave_list lights EXIT's place (Pool's); not after a pending page or the walk's close
			_pick = keep
			_refresh()
		return
	if key == KEY_ESCAPE and _mode == "camp" \
			and bool(GameData.game().get("menus", {}).get("camp_esc_keeps_light", false)):
		# Curse (game.json menus camp_esc_keeps_light; main chat 355, DOSBox lab w355 s25 / r12): Esc from the camp leaves
		# the shared light where it was, so the walking menu lights that place (FIX lit, Esc: LOOK).
		_act(choice)
		return
	_pick = items.find(choice)
	if _mode == "camp" and choice == "EXIT" and items.size() > CAMP_MENU.size():
		# The original's camp menu has no FIX: its EXIT is the 6th word, so the walking menu after it lights LOOK
		# (Combat Chat 57, DOSBox at 3:11; main chat 123's request). With FIX shown EXIT is the 7th, past the walking
		# menu's end (AREA lit): EXIT keeps the original's place.
		_pick = CAMP_MENU.find("EXIT")
	if _mode == "camp" and choice == "EXIT" and bool(GameData.game().get("menus", {}).get("camp_has_fix", false)):
		# Curse's own camp menu has FIX (Talonius' Curse gdconsts.pas campMenu, read only): its EXIT is the 7th word,
		# past the walking menu's end, so AREA lights after camp (main chat 198, DOSBox, lab ck94).
		_pick = CAMP_MENU_FIX.find("EXIT")
	_act(choice)


## Pools (game.json menus camp_own_lights; Combat 242, DOSBox lab combat242 p2/k04: TOMAS's CAST from MAGIC, Esc from the
## list: MAGIC's menu with CAST lit again, ours SCRIBE, the list's EXIT's place; Talonius' Pools camp.pas CampMainMenu,
## CampMagicMenu, CampAlterMenu keep a savedChoice each, read only): the camp's, MAGIC's and ALTER's menus each come back
## on their own light, the word last taken there; MAGIC and ALTER open on their first word.
var _own_light := {}


func _act(choice: String) -> void:
	if bool(GameData.game().get("menus", {}).get("camp_own_lights", false)) and _mode in ["camp", "magic", "alter"]:
		_own_light[_mode] = _pick
		if _mode == "camp" and choice in ["MAGIC", "ALTER"]:
			_own_light.erase(choice.to_lower())
	if (_mode == "camp" and choice in ["VIEW", "MAGIC", "REST", "ALTER", "SAVE"]) or (_mode == "magic" and choice in ["CAST", "MEMORIZE", "REST"]):
		# Curse's light back on the first word (main chat 185); Silver's by site: its camp VIEW keeps the light (main 267)
		# Champions' SAVE WHICH GAME opens on A (site camp_save; main chat 356, DOSBox)
		EclVM.menu_first(("camp_" if _mode == "camp" else "magic_") + choice.to_lower())
	match _mode:
		"camp":
			match choice:
				"SAVE":
					if SaveListScreen.on():
						_open_save_list()
					else:
						_to_menu("save", SAVE_LETTERS)
				"VIEW":
					_sheet.open(_party, "PARTY", _sel, false, 1)
					_sheet.camp_look = not _walk
				"MAGIC":
					if spells != null:
						_magic_menu()
				"REST":
					Rememorize.refill(_party, spells)
					_rest_menu()
				"ALTER": _alter_menu()
				"FIX": _fix()
				"EXIT":
					_last_target = null      # leaving camp clears it (Talonius' Curse camp.pas CampMainMenu's end)
					visible = false
					_anim.stop()
					closed.emit()
		"save":
			# Lab: after saving, the original asks QUIT TO DOS (NO lit); NO comes back to
			# the camp menu with VIEW lit (NO's place carried over).
			save_requested.emit(choice)
			_mode = "quit"
			_pick = 1
			_fire_fast = true
			_refresh()
		"quit":
			_fire_fast = false
			if choice == "YES":
				get_tree().quit()
				return
			# Death Knights (game.json menus quit_back_on_save; Combat 219, DOSBox lab combat219 f/y2: SAVE, D, NO
			# lit SAVE again; Talonius' Pools camp.pas keeps the camp's own light, read only). Pool's: VIEW.
			_pick = 0 if bool(GameData.game().get("menus", {}).get("quit_back_on_save", false)) else 1
			_show_menu()
		"rest":
			match _rest_role(choice):
				# REST TIME 00:00:00: straight back, as EXIT (main chat 93, DOSBox: the camp menu with SAVE lit, or
				# MAGIC's menu with CAST lit); ours stayed in the REST menu. Check 313.
				# R keeps the light on REST (SAVE or CAST lit after), Enter where it was (main chat 159).
				"REST": _rest_leave() if _to_rest <= 0 else _start_rest()
				"DAYS": _field = 0
				"HOURS": _field = 1
				"MINS": _field = 2
				"INC": _change(1)
				"DEC": _change(-1)
				"EXIT":
					_pick = _rest_table().size() - 1    # past the camp's and MAGIC's menus: SAVE or CAST lit
					_rest_leave()
			_refresh()
		"magic":
			match choice:
				"CAST":
					_last_target = null
					_open_list("cast")
				"MEMORIZE": _open_list("memorize")
				"SCRIBE": _open_list("scribe")
				"DISPLAY":
					_mode = "display"
					_display_top = 0
					_display_cursor = 0
					if _display_list():
						# The first row a heading (Pools): the light goes up from it, wrapping to the page's last line
						# that can be lit (dp359 k03: ALWYN's WEARING MAGICAL CLOAK; MenuVertical's SkipLabels).
						_display_cursor = _display_skip(_display_rows(), 0, _display_page_rows(), false)
					_refresh()
				"REST":
					Rememorize.refill(_party, spells)
					_rest_menu("magic")
				"EXIT":
					_pick = _magic_items().size() - 1
					_show_menu()
			_refresh()
		"list":
			match choice:
				"NEXT", "PREV":
					_turn_page(1 if choice == "NEXT" else -1)
				"EXIT": _leave_list()
				_: _choose()
		"pending":
			if choice in ["NEXT", "PREV"]:     # P169: a list longer than its page pages, as the original's MenuVertical
				_turn_page(1 if choice == "NEXT" else -1)
				return
			if _memorize_keep():
				var first := _pending_first
				_pending_first = false
				if choice == "EXIT":
					_who().cancel_learning()
					Rememorize.drop_picks(_who())
					if first:
						_mode = "magic"     # the list's page is MEMORIZE's 11 rows: its light on the 11th (f/V0)
						_open_list("memorize")
						return
				_pick = MAGIC_MENU.find("MEMORIZE")     # MAGIC's MEMORIZE lit after KEEP (f/U0)
				_magic_menu()
				return
			_mode = "confirm"
			# NO lit (lab: Pool, Curse); Silver Blades YES (game.json confirm_spells yes_lit; main chat 360).
			_pick = 0 if bool(GameData.game().get("confirm_spells", {}).get("yes_lit", false)) else 1
			_refresh()
		"confirm":
			if _starting:
				# YES: memorized at once; NO: the same character's page again, nothing picked.
				if choice == "YES":
					learn_at_once(_who())
					_next_starter()
				else:
					_who().cancel_learning()
					Rememorize.drop_picks(_who())
					_open_list("memorize")
				return
			if choice == "NO":
				if _list_kind == "scribe":
					_who().cancel_scribing()
				else:
					_who().cancel_learning()
					Rememorize.drop_picks(_who())
			_magic_menu()
		"display":
			if choice in ["NEXT", "PREV"] and _display_list():
				_display_turn(choice == "NEXT")
			elif choice == "NEXT":
				_display_top += DISPLAY_PAGE
				_refresh()
			elif choice == "PREV":
				_display_top = maxi(_display_top - DISPLAY_PAGE, 0)
				_refresh()
			else:
				_pick = 0
				# Every game: DISPLAY redraws the whole screen on its way out, so the camp's box is empty (main chat
				# 359, DOSBox: Curse pl.py check 723's start data/w359/d07-d08, Champions klab tr359/cd359 o8; Talonius'
				# Pool, Curse, Silver and Pools camp.pas CampDisplayMenu end in DisplayNoncombatInterface, read only).
				_say_lines([])
				_magic_menu()
		"whom":
			if choice == "SELECT" and _whom_off == -2:
				# Bug 19: cast on no one past the party's end: the spell is used up, nobody healed (DOSBox).
				_whom_off = 0
				_caster.forget(_cast_id)
				_sel = maxi(_party.find(_caster), 0)
				_back_to_list()
			elif choice == "SELECT" and _whom_off == 0:
				_cast(_party[_sel])
			else:
				# EXIT (or SELECT with no one lit: backs out, the spell kept): the list is built again, its last spell
				# lit, as after a cast (main chat 86, checks 252-253:
				# DOSBox, the adventure menu's and the camp's CAST, ENLARGE then EXIT: SLEEP lit below it).
				_whom_off = 0
				_sel = maxi(_party.find(_caster), 0)
				_back_to_list()
		"flame":
			_flame(choice == "HOT")
		"abort":
			if choice == "YES":
				_back_to_list()
			else:
				_flame_ask()
		"ask":
			if choice == "YES":
				_who().forget(_cast_id)
			_caster = _who()
			_back_to_list()
		"alter":
			match choice:
				"ORDER":
					_ordering = -1
					_to_menu("order", ["SELECT", "EXIT"])
				"DROP":
					if _party.size() > 1 and _drop_pick():
						_mode = "drop_pick"
						_pick = 0
						_refresh()
					elif _party.size() > 1:
						_mode = "drop"
						_pick = 1        # NO lit (lab)
						_say_name(_who().name, "WILL BE GONE")
						_refresh()
				"SPEED":
					# Pools (game.json menus speed_opens_first; main chat 363, sp363 k03; camp.pas CampSpeedMenu starts its
					# own light on the first word, read only): FASTER lit; Pool's shared light lit EXIT (SPEED's place).
					if bool(GameData.game().get("menus", {}).get("speed_opens_first", false)):
						_pick = 0
					_show_speed()
				"ICON":
					if _icon_editor == null:
						_icon_editor = IconEditor.new()
						_icon_editor.finished.connect(func(_c: bool) -> void:
							_pick = 0        # IS THIS ICON OK? YES: ORDER lit (main chat 91, DOSBox)
							# Silver Blades (game.json icon_editor back_on_icon; main chat 357, olab c340/st310/al357a
							# k10): ALTER comes back with ICON lit (the camp's own saved light).
							if bool(GameData.game().get("icon_editor", {}).get("back_on_icon", false)):
								_pick = maxi(_items().find("ICON"), 0)
							# Main chat 358 (olab c340/st310/ic358b k13: THE PARTY MAKES CAMP... gone; Talonius' Pool,
							# Curse and Silver camp.pas redraw the whole screen after the ICON page, read only): as VIEW's return.
							_say_lines([])
							_refresh())
						add_child(_icon_editor)
					_icon_editor.open(GameData.find_game_path(), _who())
				"PICS":
					_pick = 0            # lab: MONSTERS lit, not carried over
					_to_menu("pics", _pics_items().map(func(w: String) -> String: return w.split(" ")[0]))
				"LEVEL":
					var cell := _difficulty_cell()
					if cell >= 0:
						_pick = clampi((vm.read_var(cell) & 0xFF) - difficulty_base(), 0, 4)
						EclVM.menu_hl = _pick
						_mode = "level"
						_refresh()
				"EXIT":
					_pick = _alter_items().size() - 1
					_show_menu()
		"order":
			match choice:
				"SELECT":
					_ordering = _sel
					_say_name(_who().name, "HAS BEEN SELECTED")
					_pick = 0
				"PLACE":
					# Main chat 73 (check 142, DOSBox): PLACE clears the message area, through EXIT.
					_ordering = -1
					_say_lines([])
					_pick = 0
				"EXIT":
					# Main chat 87 (check 261, DOSBox): EXIT at PLACE keeps "<NAME> / HAS BEEN SELECTED" and the
					# order so far; the message stays through the camp menu and ALTER again.
					_ordering = -1
					_pick = 1
					_alter_menu()
					return
			_refresh()
		"drop_pick":
			_mode = "drop"
			_pick = 1
			_refresh()
		"drop_sure":
			if choice == "YES":
				_party.remove_at(_sel)
				_sel = mini(_sel, _party.size() - 1)
			_alter_menu()
		"drop":
			if _drop_pick():
				if choice == "YES":
					_mode = "drop_sure"
					_pick = 1
					_refresh()
				else:
					_alter_menu()
				return
			# Main chat 87 (check 264, DOSBox, the screen read every 8 ms): NO clears the message area and
			# says nothing (no "BREATHES A SIGH OF RELIEF"); the member stays lit.
			if choice == "YES":
				_party.remove_at(_sel)
				_sel = mini(_sel, _party.size() - 1)
			_lines = []
			_pick = 1
			# Curse (game.json menus drop_yes_lights_first; main chat 357, DOSBox check 723's start, lab w357 b23: YES
			# lights ALTER's ORDER, b09 / b21: NO lights DROP; Talonius' Curse menucore.pas YesNoMenu asks on the shared
			# light, NO's place first, read only): the answer's place is the light's.
			if choice == "YES" and bool(GameData.game().get("menus", {}).get("drop_yes_lights_first", false)):
				_pick = 0
			_alter_menu()
		"speed":
			match choice:
				"FASTER": speed = maxi(speed - 1, 0)
				"SLOWER": speed = mini(speed + 1, 9)
				"EXIT":
					_lines = []
					_pick = _speed_menu().size() - 1
					_alter_menu()
					return
			_show_speed()
		"level":
			# A level's letter or Enter writes the cell; Esc leaves it (camp.pas CampDifficultyMenu, read only). ALTER
			# again, the shared light where the level menu left it (as PICS' EXIT).
			var words: Array = GameData.game().get("difficulty", {}).get("menu", [])
			var lv := words.find(choice)
			if lv >= 0 and _difficulty_cell() >= 0:
				vm.write_var(_difficulty_cell(), lv + difficulty_base())
			if lv >= 0:
				_alter_menu()
				return
			_refresh()
		"pics":
			match choice:
				"MONSTERS", "PICS": show_monsters = not show_monsters
				"PORTRAITS", "ANIMATION": show_portraits = not show_portraits
				"EXIT":
					# The light keeps its index: EXIT's 3rd word lights ALTER's SPEED, PICS OFF's 2nd DROP (DOSBox).
					_pick = _pics_items().size() - 1
					_alter_menu()
					return
			_refresh()


## FASTER only above speed 0, SLOWER only below 9 (main chat 91, DOSBox: GAME SPEED: SLOWER EXIT at 0,
## FASTER SLOWER EXIT at 1, FASTER EXIT at 9; the light keeps its index).
func _speed_menu() -> Array:
	return (["FASTER"] if speed > 0 else []) + (["SLOWER"] if speed < 9 else []) + ["EXIT"]


func _show_speed() -> void:
	_mode = "speed"
	# Pools (game.json words game_speed; main chat 363, DOSBox pdlab g363/pd sp363 k03; Talonius' Pools camp.pas
	# CampSpeedMenu, gdconsts.pas, read only): GAME SPEED (0=FASTEST 9=SLOWEST) = 4.
	var line := GameData.word("game_speed", "GAME SPEED = %d (0=FASTEST 9=SLOWEST)") % speed
	_say_lines([["", GameScreen.GREEN], [line, GameScreen.GREEN]])
	if _pick >= _speed_menu().size():
		_pick = 0
	_refresh()
