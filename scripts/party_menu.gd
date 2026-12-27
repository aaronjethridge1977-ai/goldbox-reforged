class_name PartyMenu
extends Control
## The party menu the scripts open with PROGRAM 0: the training halls (each room writes its
## class bits to 0x6DA8 first) and the start of the game. Drawn as the original draws it
## (Jeremy, 2026-11-12: every screen matches the original).
##
## From the lab (chat 10, New Phlan's fighters' hall, save H): a page framed in rope (rows 0
## and 23), the party at column 1 ("NAME", "AC" at 33, "HP" at 37; the chosen member white,
## the others cyan; Home/End choose), the functions from row 12 at column 2 with their first
## letters white, "CHOOSE A FUNCTION" (magenta) on row 24 and no item lit:
## CREATE NEW CHARACTER, DROP CHARACTER, MODIFY CHARACTER, TRAIN CHARACTER (in a hall),
## VIEW CHARACTER, ADD CHARACTER TO PARTY, REMOVE CHARACTER FROM PARTY, SAVE CURRENT GAME,
## BEGIN ADVENTURING, EXIT TO DOS.
## - TRAIN: "<NAME>" (cyan) "WILL BECOME:" at row 4 column 4, "A LEVEL n <CLASS>" at row 5
##   column 10, "DO YOU WISH TO TRAIN?" (magenta) YES NO with NO lit; YES: "CONGRATULATIONS..."
##   (green, row 24) for a moment, then the menu. One who can't train (too little experience
##   or money): nothing happens. Ours (P57, an exception, Jeremy 2026-11-14) says why on row 24
##   for a moment, white, in place of CHOOSE A FUNCTION. Then a magic-user who gained a level
##   picks a new spell.
## - DROP: "DROP <NAME> FOREVER?" (yellow) YES NO, NO lit; YES: "ARE YOU SURE?" YES NO, NO lit. REMOVE: at once,
##   no question. After either the member before the one gone is lit (chat 88, DOSBox).
## - ADD: the waiting characters listed from row 2 at column 1, "ADD A CHARACTER:" ADD EXIT.
## - SAVE: "SAVE WHICH GAME:" A to J. EXIT TO DOS: "QUIT TO DOS" (yellow) YES NO, NO lit.
## - MODIFY for one who has adventured: nothing happens.
## Not yet seen in the original: the spell-learning page (drawn as the camp's spell lists).
## Removed characters wait in the roster (saved with the game) and ADD brings them back;
## DROP removes one for good. CREATE runs CharacterCreator; MODIFY runs CharacterModify for a
## character with no experience yet.

signal closed
signal level_up_done      # LEVEL UP ANYWHERE's training is over (the Conveniences, main chat 201)
signal save_requested(letter: String)
## LOAD SAVED GAME with an empty party (main chat 103): the game loads the slot and closes the hall.
signal load_requested(letter: String)
## Set by the game while handling save_requested when the save couldn't be written.
var save_failed := false

const MAGENTA := 13
const PROMPT := 14
const YES_NO := ["YES", "NO"]
const LETTERS := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]


## LOAD WHICH GAME's letters: those with a saved game in the save folder (main chat 204, P165; DOSBox, Curse's party
## creation with saves A-F, H, I: "A B C D E F H I"; Talonius' Curse LoadGame, read only).
func _load_letters() -> Array:
	var saves := GameData.save_folder(game_path)
	return LETTERS.filter(func(l): return GameData.exists(saves.path_join(GameData.save_file(l))))

var party: Array[PartyMember] = []
var roster: Array[PartyMember] = []   # characters removed from the party
var hall_mask := 0                     # 0x6DA8: the classes this hall trains (0 = no training)
## The game is won (Curse: game.json "party_menu" "won_cell", set by the game as it opens the menu; main chat 184):
## BEGIN ADVENTURING does nothing.
var game_won := false
var tables: ClassTables
var spells: SpellTable
var types: ItemTypes
var game_path := ""
var _creator: CharacterCreator
var _modifier: CharacterModify

var _sel := 0
var _mode := "menu"   # menu, confirm_train, congrats, confirm_drop, confirm_drop2, quit, quit_unsaved, save, learn, add, overwrite, newname
## The lit word: the highlight every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B, EclVM.menu_hl; main chat
## 122, Combat Chat 55): what a menu here leaves lit, the next menu anywhere lights, and the other way round.
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _plan: Array[int] = []
## Curse's "game not saved" (game.json "party_menu" "not_saved"; main chat 188, Talonius' Curse chargen.pas MainMenu
## and saveload.pas SaveGame, read only): set by a finished save, cleared as the menu opens and by any menu key but
## EXIT and SAVE. QUIT TO DOS's YES with a party and the flag clear asks the question first.
var _saved := false
var _cursor := 0
## Silver Blades' function list (game.json party_menu "vertical"): the lit line, from 0 as the menu opens; it keeps its row
## through the menu's own work, LOAD SAVED GAME too (Talonius' Silver Blades chargen.pas MainMenu: the one index passed to
## every MenuVertical, read only; DOSBox main chat 260, data/c260/st260/op/pm0.png: after LOAD from row 3 of CREATE ADD
## LOAD EXIT, row 3 of the party's list, MODIFY CHARACTER, lit; Combat Chat 170). `_fn_kept`: the hall reopened after a load.
var _fn := 0
var _fn_kept := false
# ADD's list: which waiting characters were added while it is open (shown "* NAME"; main chat 102).
var _added: Array[bool] = []
var _list: Array[int] = []
## A game whose ADD asks where from (Curse: content/<game>/game.json "party_add"; main chat 183): the files listed for the
## source chosen ({name, shown, path, import, member}), and the session's flags (the original sets them as it scans
## the party at each ADD and never clears them till the menu closes).
var _files: Array = []
var _add_evil := false
var _add_paladin := ""
## A game whose characters wait in their own files (Curse: game.json "char_file"; main chat 184): the member being
## written (REMOVE, a new character), its file name, what follows ("remove", "create"), the name being typed.
var _file_member: PartyMember
var _file_stem := ""
var _file_then := ""
var _typed := ""
var _scr: GameScreen
var _note := Label.new()               # what happened, for the bot's log
var _row24 := ""                       # P57: training's refusal, on row 24 for a moment
var _row24_color := GameScreen.YELLOW
var _row24_bg := -1                    # the note's background (-1 black): Curse's DOESN'T QUALIFY. is red on white
var _classes: Array[int] = []          # HUMAN CHANGE CLASSES' list (ClassChange; main chat 185)
var _sheet: CharacterSheet
var _rng := RandomNumberGenerator.new()
var _level_up := false                 # LEVEL UP ANYWHERE: no hall's menu, free, every ready member in turn


func _init() -> void:
	_note.visible = false
	add_child(_note)


func open(members: Array[PartyMember], mask: int) -> void:
	party = members
	hall_mask = mask
	_sel = clampi(_sel, 0, maxi(party.size() - 1, 0))
	_rng.randomize()
	if _scr == null:
		_build()
	_note.text = ""
	_saved = false
	if not _fn_kept:
		_fn = 0
	_fn_kept = false
	visible = true
	_show_menu()


func _build() -> void:
	ShopScreen._fill(self, 0)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	ShopScreen._fill(bg, 0)
	add_child(bg)
	_scr = GameScreen.new()
	add_child(_scr)
	_sheet = CharacterSheet.new()
	_sheet.visible = false
	_sheet.visibility_changed.connect(func() -> void:
		if not _sheet.visible and visible:
			_refresh())
	add_child(_sheet)


func _items() -> Array:
	# An empty party (every member removed, or PARTY CREATION's start): the original's hall offers only these four
	# (main chat 103, DOSBox at 3:11 after REMOVE x6; check 384).
	if party.is_empty():
		return _with_import(["CREATE NEW CHARACTER", "ADD CHARACTER TO PARTY", "LOAD SAVED GAME", "EXIT TO DOS"])
	var out := ["CREATE NEW CHARACTER", "DROP CHARACTER", "MODIFY CHARACTER"]
	if hall_mask > 0:
		out.append("TRAIN CHARACTER")
		if _can_change_class(_who()):
			out.append(String(_menu_cfg().get("change_class", "")))
	out.append_array(["VIEW CHARACTER", "ADD CHARACTER TO PARTY", "REMOVE CHARACTER FROM PARTY",
		"SAVE CURRENT GAME", "BEGIN ADVENTURING", "EXIT TO DOS"])
	return _with_import(out)


## P166 (2) (QoL; the Lead's answer 2026-12-06 08:45): the game's import shortcut (game.json party_menu "import_item",
## Curse's IMPORT FROM POOL) after ADD CHARACTER TO PARTY, on PARTY CREATION's menu only (a hall's is full to row 22)
## and not in lab runs (the checks compare with the original's menu).
func _with_import(items: Array) -> Array:
	var word := String(_menu_cfg().get("import_item", ""))
	if word == "" or hall_mask > 0 or OriginalBugs.lab_run():
		return items
	var at := items.find("ADD CHARACTER TO PARTY")
	items.insert(at + 1 if at >= 0 else items.size(), word)
	return items


## A game's own party menu (content/<game>/game.json "party_menu"; Curse, main chat 184).
func _menu_cfg() -> Dictionary:
	return GameData.game().get("party_menu", {})


## Silver Blades' function list is a vertical menu (game.json party_menu "vertical"; Talonius' Silver Blades chargen.pas
## MainMenu and menucore.pas MenuVertical, read only; DOSBox main chat 255, lab data/c256/sbl255/tr/tr1_00136.png): the
## functions green from row 12 at its column, the lit line inverse, CHOOSE A FUNCTION then SELECT (lit) on row 24.
## Up / Down move the lit line (wrapping), Enter or S runs it; no letter picks a function and Home / End move no member
## (the list drops them: PICK CHARACTER chooses the member). Empty: Pool's and Curse's letters.
func _vertical() -> Dictionary:
	return _menu_cfg().get("vertical", {})


## Curse's HUMAN CHANGE CLASSES (Talonius' Curse chargen.pas MainMenu, read only; DOSBox, lab data/c184/guy: shown with
## MATHEW or MARK lit in Tilverton's hall, gone with LEDERA): in a hall, the lit member a human (the game record's race
## byte) with no level in an earlier class (its old class levels all 0). The change itself: not built yet.
func _can_change_class(m: PartyMember) -> bool:
	var cc := _menu_cfg()
	if m == null or String(cc.get("change_class", "")) == "":
		return false
	# Silver Blades shows it whenever training is open (game.json party_menu "change_class_always"; Talonius' Silver
	# Blades chargen.pas MainMenu, read only: the hall's train mask or free training; DOSBox main chat 258, lab
	# data/c258/cc258/o/menu_00234.png): PICK CHARACTER chooses the member, ChangeClass then says who doesn't qualify.
	if bool(cc.get("change_class_always", false)):
		return true
	var raw: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var race_at := String(cc.get("race_at", "0")).hex_to_int()
	var old_at := String(cc.get("old_levels_at", "0")).hex_to_int()
	if raw.size() <= old_at + 7 or raw[race_at] != int(cc.get("human", 7)):
		return false
	for i in 8:
		if raw[old_at + i] != 0:
			return false
	return true


# --- Drawing ------------------------------------------------------------------------------

func _frame() -> void:
	_scr.clear()
	for c in 40:
		_scr.tile(c, 0, 22)
		_scr.tile(c, 23, 22)
	for r in range(1, 23):
		_scr.tile(0, r, 21)
		_scr.tile(39, r, 21)
	for r in [0, 23]:
		_scr.tile(0, r, 20)
		_scr.tile(39, r, 20)


func _draw_party() -> void:
	if party.is_empty():          # the original draws no heading over an empty party (main chat 103)
		return
	_scr.text(1, 2, "NAME", GameScreen.WHITE)
	_scr.text(33, 2, "AC", GameScreen.WHITE)
	_scr.text(37, 2, "HP", GameScreen.WHITE)
	for i in mini(party.size(), 8):
		var m: PartyMember = party[i]
		_scr.text(1, 4 + i, m.name.left(15), GameScreen.WHITE if i == _sel else GameScreen.name_color(m))
		var ac := str(m.ac)
		_scr.text(35 - ac.length(), 4 + i, ac, GameScreen.GREEN)
		var hp := str(m.hp)
		_scr.text(39 - hp.length(), 4 + i, hp, GameScreen.GREEN if m.hp >= m.hp_max else GameScreen.YELLOW)


## TRAIN's class word for engine class `c`: the game's own list when game.json "class_words_at" names it (Champions:
## START.EXE's unpacked image 0xCBBA, a 27-byte Pascal string a class, the engine's order: MAGE, KNIGHT; main chat 270,
## DOSBox t270_*), else Pool's names.
func _class_word(c: int) -> String:
	var at := String(GameData.game().get("class_words_at", ""))
	if at != "" and game_path != "":
		var img := KrynnTraining._img(game_path)
		var o := at.hex_to_int() + 27 * c
		if o >= 0 and o < img.size() and img[o] > 0 and o + 1 + img[o] <= img.size():
			return img.slice(o + 1, o + 1 + img[o]).get_string_from_ascii().to_upper()
	return ClassTables.CLASS_NAMES[c]


func _refresh() -> void:
	if _scr == null or not visible:
		return
	_frame()
	match _mode:
		"confirm_train", "congrats":
			var m := _who()
			# Death Knights draws the name in the party list's colour (party_menu train_name_colour; f/t70: AXEL GREASE light
			# magenta, the can-level-up colour; Pools' TrainingMenu DisplayCreatureName, read only).
			_scr.text(4, 4, m.name, GameScreen.name_color(m) if bool(_menu_cfg().get("train_name_colour", false)) else GameScreen.CYAN)
			_scr.text(5 + m.name.length(), 4, "WILL BECOME:", GameScreen.GREEN)
			for i in _plan.size():
				var c := _plan[i]
				var line := ("A LEVEL %d %s" if i == 0 else "AND A LEVEL %d %s") % [m.level_in(c) + (0 if _mode == "congrats" else 1), _class_word(c)]
				_scr.text(10 if i == 0 else 6, 5 + i, line, GameScreen.GREEN)
			if _mode == "confirm_train":
				_scr.text(0, 24, "DO YOU WISH TO TRAIN?", MAGENTA)
				_scr.menu_line(24, YES_NO, 22, EclVM.menu_lit(YES_NO.size()))
			else:
				_scr.text(0, 24, "CONGRATULATIONS...", GameScreen.GREEN)
		"add_from":
			var q := String(_add_cfg().get("prompt", "ADD FROM WHERE?"))
			_scr.text(0, 24, q, MAGENTA)
			_scr.menu_line(24, _add_words(), q.length() + 1, EclVM.menu_lit(_add_words().size()))
		"add":
			# P175 (Jeremy, 0.1.9: ADD > POOL's ~50 names ran over the frame and row 24): the list is a page of rows 2-22
			# (21 names) with NEXT / PREV on row 24 while there is more (see _add_menu).
			for i in range(_add_top, mini(_add_top + ADD_PAGE, _add_count())):
				var shown: String = ("* " if i < _added.size() and _added[i] else "") + _add_name(i)
				var row := 2 + i - _add_top
				if i == _cursor and GameScreen.inverse_highlight():
					_scr.text_inverse(1, row, shown, GameScreen.WHITE)
				else:
					_scr.text(1, row, shown, GameScreen.WHITE if i == _cursor else int(_add_cfg().get("list_color", GameScreen.CYAN)))
				_scr.list_line(row, i)
			_scr.list_chosen(_cursor)
			if _row24 != "":
				_scr.text(0, 24, _row24, _row24_color)
			else:
				_scr.text(0, 24, "ADD A CHARACTER:", MAGENTA)
				var words := _add_menu()
				_scr.menu_line(24, words, 17, EclVM.menu_lit(words.size()))
		"learn":
			# The original (Player 3's still after ELWEN trained): "<NAME>'S" cyan and " SPELLS TO
			# CHOOSE FROM" green on row 1, rope on row 2; from row 5 a level heading (magenta,
			# column 1) wherever the level changes and the spells at column 3, green, the lit one
			# white (the last at first); row 24 "CHOOSE SPELL:" LEARN.
			var who := _who().name + "'S"
			_scr.text(1, 1, who, GameScreen.name_color(_who()) if bool(_menu_cfg().get("train_name_colour", false)) else GameScreen.CYAN)
			_scr.text(2 + who.length(), 1, GameData.word("spells_to_choose", "SPELLS TO CHOOSE FROM"), GameScreen.GREEN)
			for c in 40:
				_scr.tile(c, 2, 22)
			# Main chat 207 (P174's look, DOSBox, Curse: lab data/c207/p174 b03, b04) and chat 210 (Pool: chat 156's
			# l0-l4, DARKSTAR's two pages): the rope meets the side frame in knots (tile 20) in both games.
			_scr.tile(0, 2, 20)
			_scr.tile(39, 2, 20)
			# P136 (Jeremy, 0.1.8: SHAZAM's 3rd-level list ran past the frame onto row 24): the original pages it as the
			# camp's lists, 18 rows (5-22) headings included, LEARN NEXT / LEARN PREV (Player 41's p41t1, ELWEN at magic-user
			# 5: rows 5-22 1ST LEVEL .. DISPEL MAGIC lit, NEXT, eight Homes to FIREBALL; p35e2 the same; no EXIT).
			var rows := _learn_rows()
			for r in range(_top, mini(_top + LEARN_PAGE, rows.size())):
				var it: Array = rows[r]
				var sr := 5 + r - _top
				if it[1] < 0:
					_scr.text(1, sr, it[0], MAGENTA)
				else:
					if it[1] == _cursor and GameScreen.inverse_highlight():
						# Main chat 207 (P174's look, DOSBox: LEDERA magic-user 6 -> 7, FIREBALL and REMOVE CURSE lit on
						# both pages): Curse's learn list is its MEMORIZE menu, the lit spell in inverse (Talonius' Curse
						# spell selection, read only).
						_scr.text_inverse(3, sr, it[0], GameScreen.WHITE)
					else:
						_scr.text(3, sr, it[0], GameScreen.WHITE if it[1] == _cursor else GameScreen.GREEN)
					_scr.list_line(sr, it[1])
			_scr.list_chosen(_cursor)
			_scr.text(0, 24, "CHOOSE SPELL:", MAGENTA)
			var words := _learn_menu()
			# Death Knights: LEARN right after the colon (menus choose_spell_col 13, as its camp lists; f/th1).
			_scr.menu_line(24, words, int(GameData.game().get("menus", {}).get("choose_spell_col", 14)), EclVM.menu_lit(words.size()))
		"knight_order":
			for ln in _knight.get("lines", []):
				_scr.text(int(ln[0]), int(ln[1]), String(ln[2]), GameScreen.GREEN)
			var kw := _knight_words()
			_scr.menu_line(24, kw, 0, EclVM.menu_lit(kw.size()))
		"change_class":
			# Curse's PICK NEW CLASS (DOSBox, lab data/c185/cc k02): the label magenta on row 2, the classes from row 3, the
			# lit one in inverse; SELECT EXIT on row 24, SELECT lit.
			_scr.text(1, 2, String(ClassChange._cfg().get("title", "PICK NEW CLASS")), MAGENTA)
			for i in _classes.size():
				var s := ClassChange.class_name_of(_classes[i], game_path)
				if i == _cursor and GameScreen.inverse_highlight():
					_scr.text_inverse(1, 3 + i, s, GameScreen.WHITE)
				else:
					_scr.text(1, 3 + i, s, GameScreen.WHITE if i == _cursor else GameScreen.GREEN)
				_scr.list_line(3 + i, i)
			_scr.list_chosen(_cursor)
			if _row24 != "":
				_scr.text(0, 24, _row24, _row24_color)
			else:
				_scr.menu_line(24, CHANGE_MENU, 0, EclVM.menu_lit(CHANGE_MENU.size()))
		_:
			_draw_party()
			var items := _items()
			var vert := _vertical()
			_fn = clampi(_fn, 0, maxi(items.size() - 1, 0))
			for i in items.size():
				if vert.is_empty():
					_scr.menu_line(12 + i, [items[i]], 2, -1)
					continue
				var vc := int(vert.get("col", 9))
				if _mode == "menu" and _row24 == "" and i == _fn:
					_scr.text_inverse(vc, 12 + i, items[i], GameScreen.WHITE)
				else:
					_scr.text(vc, 12 + i, items[i], GameScreen.GREEN)
				if _mode == "menu":
					_scr.list_line(12 + i, i)
			if not vert.is_empty() and _mode == "menu":
				_scr.list_chosen(_fn)
			match _mode:
				"menu":
					if not vert.is_empty() and _row24 == "":
						# Death Knights: no prompt, SELECT from column 0 (DOSBox lab combat224 f/t30; Pools' MainMenu, read only).
						var q := String(vert.get("prompt", "CHOOSE A FUNCTION"))
						_scr.text(0, 24, q, MAGENTA)
						_scr.menu_line(24, VERTICAL_MENU if q != "" else ["SELECT"], q.length() + 1 if q != "" else 0, 0)
					elif _row24 != "" and _row24_bg >= 0:
						_scr.text_inverse(0, 24, _row24, _row24_bg)
						_scr.text(0, 24, _row24, _row24_color)
					elif _row24 != "":
						_scr.text(0, 24, _row24, _row24_color)
					else:
						_scr.text(0, 24, "CHOOSE A FUNCTION", MAGENTA)
				"pick":
					_scr.text(0, 24, "PICK CHARACTER", MAGENTA)
					_scr.menu_line(24, _pick_words(), 15, EclVM.menu_lit(_pick_words().size()))
				"confirm_drop":
					var q := "DROP %s FOREVER?" % _who().name
					_scr.text(0, 24, q, PROMPT)
					_scr.menu_line(24, YES_NO, q.length() + 1, EclVM.menu_lit(YES_NO.size()))
				"overwrite":
					var q := String(_file_cfg().get("overwrite", "OVERWRITE %s?")) % _file_stem
					_scr.text(0, 24, q, PROMPT)
					_scr.menu_line(24, YES_NO, q.length() + 1, EclVM.menu_lit(YES_NO.size()))
				"newname":
					_scr.text(0, 24, String(_file_cfg().get("new_name", "NEW FILE NAME:")), GameScreen.GREEN)
					_scr.text(int(_file_cfg().get("name_column", 16)), 24, _typed, GameScreen.WHITE)
				"confirm_drop2":
					_scr.text(0, 24, "ARE YOU SURE?", PROMPT)
					_scr.menu_line(24, YES_NO, 14, EclVM.menu_lit(YES_NO.size()))
				"quit":
					_scr.text(0, 24, "QUIT TO DOS", PROMPT)
					_scr.menu_line(24, YES_NO, 12, EclVM.menu_lit(YES_NO.size()))
				"quit_unsaved":
					var q := String(_menu_cfg().get("not_saved", ""))
					_scr.text(0, 24, q, PROMPT)
					_scr.menu_line(24, YES_NO, q.length() + 1, EclVM.menu_lit(YES_NO.size()))
				"save":
					_scr.text(0, 24, "SAVE WHICH GAME:", MAGENTA)
					_scr.menu_line(24, LETTERS, 17, -1)
				"load":
					_scr.text(0, 24, "LOAD WHICH GAME:", MAGENTA)
					_scr.menu_line(24, _load_letters(), 17, -1)
	_scr.update()


const CHANGE_MENU := ["SELECT", "EXIT"]
var _knight := {}     # KNIGHT CHANGE ORDER's page (KnightOrder.page)


## CHANGE EXIT; EXIT alone for a member who doesn't qualify while ORIGINAL'S BUGS is off (the original changes him too).
func _knight_words() -> Array:
	if bool(_knight.get("qualified", false)):
		return ["CHANGE", "EXIT"]
	# Champions offers EXIT alone to one who doesn't qualify (game.json knight_order "unqualified_exit_only").
	return ["CHANGE", "EXIT"] if OriginalBugs.on() and not bool(KnightOrder.cfg().get("unqualified_exit_only", false)) else ["EXIT"]


## HUMAN CHANGE CLASSES (Curse; ClassChange): the classes the lit member may take, or "<NAME> DOESN'T QUALIFY." (red
## on white) for a moment.
func _change_class() -> void:
	var m := _who()
	if m != null and game_path != "" and KnightOrder.active():
		# Death Knights' KNIGHT CHANGE ORDER (Combat 225; KnightOrder): the petition page, or nothing.
		_knight = KnightOrder.page(m, game_path)
		if _knight.is_empty():
			return
		_mode = "knight_order"
		EclVM.menu_hl = 0
		_refresh()
		return
	if m == null or game_path == "" or bool(_menu_cfg().get("change_class_unbuilt", false)):
		return
	_classes = ClassChange.choices(m, game_path)
	if _classes.is_empty():
		# PrintAndPause: game speed x 0.1 s, as ADD's notes (main chat 218, DOSBox at Tilverton's hall, MATHEW at Wisdom 14:
		# red on white from column 0, gone ~0.12-0.15 s after H at the lab's speed in four polls; ours held Pool's 0.225).
		_say_24(String(ClassChange._cfg().get("no_class", "%s DOESN'T QUALIFY.")) % m.name, 4, false,
				float(ClassChange._cfg().get("pause_per_speed", 0.1)), GameScreen.WHITE)
		return
	_cursor = 0
	_pick = 0
	_mode = "change_class"
	_refresh()


## The pick made: the change, "<NAME> IS NOW A 1ST LEVEL <CLASS>." (light green) on row 24 for a moment over the list,
## then the hall's menu.
func _change_class_to(i: int) -> void:
	var m := _who()
	var c := _classes[i]
	ClassChange.apply(m, c, game_path, tables, spells, types)
	m.recalculate(types)
	var msg := String(ClassChange._cfg().get("done", "%s IS NOW A 1ST LEVEL %s.")) % [m.name, ClassChange.class_name_of(c, game_path)]
	_note.text = msg
	await _say_24(msg, GameScreen.GREEN)
	_show_menu()


func _show_menu() -> void:
	_mode = "menu"
	_refresh()


## QoL 5 (Q10): SAVE CURRENT GAME opens the saved games' list in place of the letter prompt.
var _save_list: SaveListScreen


func _open_save_list() -> void:
	if _save_list == null:
		_save_list = SaveListScreen.new()
		add_child(_save_list)
		_save_list.picked.connect(func(slot: String) -> void:
			save_failed = false
			save_requested.emit(slot)
			_note.text = "COULDN'T SAVE THE GAME." if save_failed else "GAME SAVED."
			_saved = not save_failed
			_show_menu())
		_save_list.cancelled.connect(_show_menu)
	_save_list.open("save", game_path)


## The hall's refusals (TRAIN's four, MODIFY's): START.EXE 0x709:0xD68 clears row 24, prints the text in yellow (GAME.OVR
## passes 14), waits a script DELAY (game speed x 225 ms, 0x709:0xDBE) and clears row 24; then CHOOSE A FUNCTION
## (main chat 124, DOSBox at 3:11 at speed 4: TRAINING COSTS 1000 GP. 0.2-0.9 s; at speed 0 it lasts no time).
## The wait reads no keys (a plain Delay): one typed meanwhile stays in the BIOS buffer and the menu after takes the
## last (main chat 125, DOSBox at 3:11, speed 4: End, End during TRAINING COSTS 1000 GP. moved the light once).
func _say_24(text: String, color: int = GameScreen.YELLOW, then_blank := false, per_speed := 0.225, bg := -1) -> void:
	_row24 = text
	_row24_color = color
	_row24_bg = bg
	_noting = true
	_refresh()
	await SafeWait.secs(self, CampScreen.TEXT_SPEED * per_speed)     # P104: speed 4's pace whatever SETTINGS says
	if then_blank and _row24 == text:
		# Curse's paladin refusal pauses again on the cleared row (main chat 183, DOSBox: ~0.1 s each at the lab's speed).
		_row24 = " "
		_refresh()
		await SafeWait.secs(self, CampScreen.TEXT_SPEED * per_speed)
		text = " "
	_noting = false
	if _row24 == text:
		_row24 = ""
		_refresh()
	var ev := _typed_ahead.take()
	if ev != null and visible:
		_unhandled_input(ev)


var _noting := false                      # a row-24 note's wait is running
var _typed_ahead := KeyBurst.new()        # the keys typed during it (the get-key's burst rule: main chat 127)


# --- Actions (the bot calls these too) ----------------------------------------------------

func _create() -> void:
	if _creator == null:
		_creator = CharacterCreator.new()
		_creator.created.connect(_on_created)
		_creator.cancelled.connect(_show_menu)
		add_child(_creator)
	_creator.tables = tables
	_creator.spells = spells
	_creator.types = types
	_creator.open(game_path)


func _modify() -> void:
	if _modifier == null:
		_modifier = CharacterModify.new()
		_modifier.finished.connect(func(_c: bool) -> void: _show_menu())
		add_child(_modifier)
	_modifier.tables = tables
	_modifier.spells = spells
	_modifier.types = types
	var m := _who()
	# P170 (main chat 204): Curse's page has no portrait (chargen "portraits": false, as creation and VIEW); MODIFY drew
	# Pool's head and body choices from Curse's files: a head over a sliver of shoulders.
	var pic := CharacterCreator.portrait_for(game_path, maxi(m.raw[0xBB] - 1, 0), maxi(m.raw[0xBC] - 1, 0)) \
			if CurseCreation.portraits() else null
	_modifier.open(game_path, m, pic)


func _on_created(m: PartyMember) -> void:
	if OriginalSave.char_file_ext() != "":
		_to_file(m, "create")      # Curse: a new character goes to its own file (SaveChar), not the party
		return
	roster.append(m)
	_show_menu()


# --- A character's own file (Curse's <NAME>.GUY; main chat 184) -----------------------------------

## Writes `m` to its own file (Talonius' Curse saveload.pas SaveChar, read only; DOSBox, lab data/c184/guy): the name
## made a file name (PoolImport.file_stem); an existing file asks "OVERWRITE <NAME>? " (yellow) YES NO, NO lit, and NO
## asks "NEW FILE NAME: " (green, up to 8 letters, white from column 16) and asks again while that one exists too.
func _to_file(m: PartyMember, then: String) -> void:
	_file_member = m
	_file_stem = PoolImport.file_stem(m.name)
	_file_then = then
	_file_next()


func _file_cfg() -> Dictionary:
	return GameData.game().get("char_file", {})


func _file_next() -> void:
	if GameData.exists(GameData.save_folder(game_path).path_join(_file_stem + "." + OriginalSave.char_file_ext())):
		_pick = 1
		_mode = "overwrite"
		_refresh()
		return
	_file_write()


func _file_write() -> void:
	OriginalSave.write_char_file(game_path, _file_stem, _file_member)
	_note.text = "%s -> %s.%s" % [_file_member.name, _file_stem, OriginalSave.char_file_ext()]
	if _file_then == "remove":
		var i := party.find(_file_member)
		if i >= 0:
			party.remove_at(i)
			_sel = clampi(i - 1, 0, maxi(party.size() - 1, 0))
	_file_member = null
	_show_menu()


func _who() -> PartyMember:
	return party[_sel] if _sel < party.size() else null


func _train() -> void:
	var m := _who()
	if m == null or tables == null:
		return
	var plan := m.training_plan(tables, hall_mask, not Conveniences.keep_xp())
	if plan.has("error"):
		_note.text = plan.error
		_say_24(plan.error)           # GAME.OVR 0x1C359-0x1C67F
		return
	_plan.assign(plan.classes)
	_note.text = ""
	# NO lit (lab); Death Knights lights YES (party_menu train_yes_lit; DOSBox lab combat224 f/t70; Pools' TrainingMenu)
	_pick = 0 if bool(_menu_cfg().get("train_yes_lit", false)) else 1
	_mode = "confirm_train"
	_refresh()


func _do_train() -> void:
	var m := _who()
	var learn := m.train(tables, spells, _plan, _rng, not _level_up)
	if CurseTraining.active() and types != null:
		# Curse's TRAIN works the class stats out again (RecalcClassStats): VIEW then shows the new THAC0 (main chat 200,
		# DOSBox, check 752: a paladin 8 to 9 showed THAC0 9 at the hall's VIEW; ours kept the old figure).
		m.recalculate(types)
	_note.text = "CONGRATULATIONS..."
	if learn and spells != null:
		_list = m.learnable_spells(spells)
		if not _list.is_empty():
			# The original lights the first page's last spell (Player 3: the last of a short list; p41t1: DISPEL
			# MAGIC, the last on page one of 27 rows), LEARN lit.
			_top = 0
			_pick = 0
			var rows := _learn_rows()
			_cursor = 0
			for r in mini(LEARN_PAGE, rows.size()):
				if rows[r][1] >= 0:
					_cursor = rows[r][1]
			_mode = "learn"
			_refresh()
			return
	_mode = "congrats"
	_refresh()
	await SafeWait.secs(self, (1.5 if _level_up else 0.6) * CampScreen.text_scale())     # P104
	if _mode == "congrats":
		_after_train_step()


## After a level's CONGRATULATIONS (and its spell pick). The Conveniences (main chat 201): with FULL EXPERIENCE KEPT on,
## one TRAIN goes on through every level the experience reaches (the hall's fee each, while it can be paid); LEVEL UP
## ANYWHERE trains every ready member so, free, then hands back to the walking screen. Else the hall's menu.
func _after_train_step() -> void:
	# Death Knights: the can-level-up byte worked out again once the training (and its spell pick) is done (DOSBox lab
	# combat224: 1 to 0 for all five trained, MOONSHINE still light magenta over her pick, f/th1; Pools charhlp.pas
	# CanLevelUp after every training, read only). No table (every other game), no change.
	if _who() != null:
		LevelFlag.refresh(_who())
	if _level_up or Conveniences.keep_xp():
		var m := _who()
		var plan := m.training_plan(tables, Conveniences.all_classes() if _level_up else hall_mask,
				not Conveniences.keep_xp(), _level_up) if m != null else {}
		if plan.has("classes"):
			_plan.assign(plan.classes)
			_do_train()
			return
	if _level_up:
		_level_up_next()
		return
	_show_menu()


## LEVEL UP ANYWHERE (the Conveniences, main chat 201): trains every member Conveniences.ready finds, one after
## another, on the hall's own screens (WILL BECOME, CONGRATULATIONS, the spell pick); no menu, no fee.
func open_level_up(members: Array[PartyMember]) -> void:
	party = members
	hall_mask = Conveniences.all_classes()
	_rng.randomize()
	if _scr == null:
		_build()
	_note.text = ""
	_level_up = true
	_sel = -1
	visible = true
	_level_up_next()


func _level_up_next() -> void:
	for i in range(_sel + 1, party.size()):
		if Conveniences.ready(party[i], tables):
			_sel = i
			var plan := party[i].training_plan(tables, hall_mask, not Conveniences.keep_xp(), true)
			if plan.has("classes"):
				_plan.assign(plan.classes)
				_do_train()
				return
	_level_up = false
	_sel = 0
	_mode = "menu"
	visible = false
	level_up_done.emit()


const LEARN_PAGE := 18                 # the learn page's rows, 5-22 (p41t1)
var _top := 0                          # the learn page's first row on the screen


## The learn page's rows: [text, -1] for a level's heading wherever the level changes, [name, index in _list].
func _learn_rows() -> Array:
	var out: Array = []
	var last_level := 0
	for i in _list.size():
		var lv := spells.level(_list[i])
		if lv != last_level:
			last_level = lv
			out.append([CharacterSheet.level_word(lv), -1])
		out.append([spells.names[_list[i]].to_upper(), i])
	return out


func _learn_row_of(i: int) -> int:
	var rows := _learn_rows()
	for r in rows.size():
		if rows[r][1] == i:
			return r
	return 0


## LEARN, NEXT while rows lie below the page, PREV while a spell lies above it (the camp's _list_menu).
func _learn_menu() -> Array:
	var rows := _learn_rows()
	var words: Array = ["LEARN"]
	if _top + LEARN_PAGE < rows.size():
		words.append("NEXT")
	for r in mini(_top, rows.size()):
		if rows[r][1] >= 0:
			words.append("PREV")
			break
	return words


## NEXT / PREV as the camp's _turn_page: the last page shows the list's last rows, the light keeps its screen row,
## and off a heading NEXT goes to the spell below, PREV to the one above.
func _learn_page(step: int) -> void:
	var rows := _learn_rows()
	var sr := _learn_row_of(_cursor) - _top
	if step > 0:
		_top = mini(_top + LEARN_PAGE, maxi(rows.size() - LEARN_PAGE, 0))
	else:
		_top = maxi(_top - LEARN_PAGE, 0)
	var r := clampi(_top + sr, 0, maxi(rows.size() - 1, 0))
	while r >= 0 and r < rows.size() and rows[r][1] < 0:
		r += 1 if step > 0 else -1
	if r < 0 or r >= rows.size():
		r = clampi(_top + sr, 0, rows.size() - 1)
		while r < rows.size() - 1 and rows[r][1] < 0:
			r += 1
	_cursor = maxi(rows[r][1], 0)
	_refresh()


## What the screen shows (for the lab's headless checks).
func screen_text() -> String:
	return "%s | %s" % [_mode, _note.text]


func _pick_member(d: int) -> void:
	if party.is_empty():
		return
	_sel = (_sel + d + party.size()) % party.size()
	_refresh()


# --- Keys ---------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or not event is InputEventKey or _sheet.visible \
			or (_creator != null and _creator.visible) or (_modifier != null and _modifier.visible):
		return
	if event is InputEventKey:
		var dk := KeyBurst.menu_key(event as InputEventKey)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
	get_viewport().set_input_as_handled()
	if _noting:
		_typed_ahead.add(event as InputEventKey)
		return
	if _mode in ["learn", "add"]:
		event = KeyBurst.ext_digit(event as InputEventKey)     # the lists' digits as the keypad's keys (main chat 157)
	var key := (event as InputEventKey).keycode
	var up := key in [KEY_HOME, KEY_KP_7, KEY_UP]
	var down := key in [KEY_END, KEY_KP_1, KEY_DOWN]
	var enter := key in [KEY_ENTER, KEY_KP_ENTER]
	var esc := key == KEY_ESCAPE
	match _mode:
		"menu":
			# The hall's menu moves the lit member on Home / End and on 7 / 1 (GAME.OVR 0x2CC8C makes the digits the
			# keypad's keys, 0x2CF60); Up / Down, 8 and 2 do nothing (Combat Chat 57, DOSBox at 3:11, check 103's
			# start; main chat 123's request). It wraps both ways.
			if not _vertical().is_empty():
				var fns := _items()
				if fns.is_empty():
					return
				if key in [KEY_UP, KEY_KP_8, KEY_DOWN, KEY_KP_2]:
					_fn = posmod(_fn + (-1 if key in [KEY_UP, KEY_KP_8] else 1), fns.size())
					_refresh()
				elif enter or key == KEY_S:
					var fit := String(fns[clampi(_fn, 0, fns.size() - 1)])
					if not fit.left(1) in ["E", "S"]:
						_saved = false
					_function(fit)
					return
				# P228 (a) (QoL; Jeremy via the Lead, 2026-12-19): a function's first letter runs it, nothing drawn (the
				# original's list takes no letters: DOSBox, Combat Chat 179, frames combat177/op/pc_*). S stays SELECT,
				# the original's key; the first line with the letter wins; off in lab runs (the checks match the original).
				if not OriginalBugs.lab_run():
					for n in fns.size():
						if String(fns[n]).unicode_at(0) == key:
							_fn = n
							if not String(fns[n]).left(1) in ["E", "S"]:
								_saved = false
							_function(String(fns[n]))
							return
				return
			var m_up := key in [KEY_HOME, KEY_KP_7, KEY_7]
			if m_up or key in [KEY_END, KEY_KP_1, KEY_1]:
				_pick_member(-1 if m_up else 1)
				return
			for it in _items():
				if String(it).unicode_at(0) == key:
					if not String(it).left(1) in ["E", "S"]:
						_saved = false
					# Curse's menu is a horizontal one over its letters (game.json party_menu "letters"; Talonius' Curse
					# gdconsts.pas charMenu, read only): a letter leaves the shared highlight on its word, so VIEW's bar
					# opens lit at V's place (main chat 200, DOSBox, check 752: EXIT lit, the sixth word).
					var letters := String(GameData.game().get("party_menu", {}).get("letters", ""))
					if letters != "":
						EclVM.menu_hl = maxi(letters.split(" ").find(String(it).left(1)), 0)
					_function(it)
					return
		"pick":
			if up or down or key in [KEY_KP_7, KEY_KP_1]:
				_pick_member(-1 if up or key == KEY_KP_7 else 1)
				return
			if key == KEY_COMMA or key == KEY_PERIOD or key == KEY_LEFT or key == KEY_RIGHT:
				EclVM.menu_step(_pick_words().size(), -1 if key in [KEY_COMMA, KEY_LEFT] else 1)
				_refresh()
				return
			var word := ""
			if enter:
				word = _pick_words()[EclVM.menu_lit(_pick_words().size())]
			elif key == KEY_S:
				word = "SELECT"
			elif (key == KEY_E and "EXIT" in _pick_words()) or esc:
				word = "EXIT"
			if word == "SELECT":
				var item := _picking
				_picking = ""
				_mode = "menu"
				_picked = true
				_function(item)
				_picked = false
				if _mode == "menu":
					_refresh()
			elif word == "EXIT":
				_picking = ""
				_show_menu()
		"confirm_train", "confirm_drop", "confirm_drop2", "quit", "quit_unsaved":
			# The hall's questions take only Y and N: Enter and Left / Right do nothing, the
			# light stays on NO (main chat 89, DOSBox at 3:11: DO YOU WISH TO TRAIN?, QUIT TO DOS; check 289;
			# Q24 extended, as the temple's).
			var yes := key == KEY_Y
			# Esc does nothing at any of them (main chat 94 and 95, DOSBox at 3:11: DO YOU WISH TO TRAIN?, QUIT TO
			# DOS, DROP <NAME> FOREVER?, ARE YOU SURE?; checks 319, 321).
			var no := key == KEY_N
			# Curse (game.json menus enter_takes_lit; Talonius' Curse menucore.pas YesNoMenu / MenuHorizontal, read only):
			# comma and period move the light, Enter takes the lit word; the arrows still do nothing (P177, Combat Chat 147,
			# DOSBox from check 752's start, lab combat147/p177: t1 comma YES lit, period NO, comma, Enter trained (seed
			# ff75d31d -> b1f7a9db); t2 Left / Right left NO lit, Enter with NO: the menu, no dice; comma, Enter: LEVEL 9).
			if bool(GameData.game().get("menus", {}).get("enter_takes_lit", false)):
				if key == KEY_COMMA or key == KEY_PERIOD:
					EclVM.menu_step(YES_NO.size(), -1 if key == KEY_COMMA else 1)
					_refresh()
					return
				if enter:
					yes = EclVM.menu_lit(YES_NO.size()) == 0
					no = not yes
			if yes:
				match _mode:
					"confirm_train": _do_train()
					"confirm_drop":
						# Chat 88 (DOSBox): YES asks again, ARE YOU SURE? (yellow) YES NO, NO lit.
						_mode = "confirm_drop2"
						_pick = 1
						_refresh()
					"confirm_drop2":
						# Main chat 185 (DOSBox, Pool's 3:11 hall and Curse's Tilverton hall, row 24 read every ~8 ms): the
						# farewell on row 24 (light green) for a moment with the member still listed, then the drop
						# (Talonius' Pool and Curse chargen.pas DropCharacterMenu, read only: "YOU DUMP <NAME> OUT BACK."
						# for a member out of action, not yet seen). Ours had dropped at once, saying nothing.
						var m: PartyMember = party[_sel]
						var out := m.status != PartyMember.STATUS_OKAY and m.status != PartyMember.STATUS_ANIMATED
						_mode = "menu"
						await _say_24((("YOU DUMP %s OUT BACK." if out else "%s BIDS YOU FAREWELL.") % m.name).left(40), GameScreen.GREEN)
						OriginalSave.delete_char_files(game_path, m)     # Curse: its own files too (main chat 184)
						party.erase(m)
						# Chat 88 (DOSBox): the member before the dropped one is lit (the first if it was the first).
						_sel = clampi(_sel - 1, 0, maxi(party.size() - 1, 0))
						_show_menu()
					"quit":
						# Curse (main chat 188, DOSBox at Tilverton's hall, lab data/c188/q): with a party and no save
						# since the menu's last other key, "GAME NOT SAVED.  QUIT ANYWAY?" (yellow) YES NO, NO lit.
						if String(_menu_cfg().get("not_saved", "")) != "" and not party.is_empty() and not _saved:
							_mode = "quit_unsaved"
							_pick = 1
							_refresh()
						else:
							get_tree().quit()
					"quit_unsaved": get_tree().quit()
			elif no:
				if _mode == "quit_unsaved":
					# NO saves: the SAVE WHICH GAME: prompt, then the menu (DOSBox; Esc there back to the menu).
					_function("SAVE CURRENT GAME")
					return
				if _mode in ["confirm_drop", "confirm_drop2"]:
					# Main chat 185 (DOSBox, both games' halls): NO at either question: "<NAME> BREATHES A SIGH OF RELIEF."
					# for a moment (cut at 40 columns: Pool's THRENDER GRONE loses the stop).
					_mode = "menu"
					_say_24(("%s BREATHES A SIGH OF RELIEF." % _who().name).left(40), GameScreen.GREEN)
					return
				_show_menu()
		"overwrite":
			# YesNoMenu: Y or N only.
			if key == KEY_Y:
				_file_write()
			elif key == KEY_N:
				_typed = ""
				_mode = "newname"
				_refresh()
		"newname":
			# ReadString: Enter or Esc ends; an empty name asks again; Backspace; any key from space to z added.
			if enter or esc:
				if _typed != "":
					_file_stem = _typed
					_file_next()
				else:
					_refresh()
			elif key == KEY_BACKSPACE:
				_typed = _typed.left(_typed.length() - 1)
				_refresh()
			elif _typed.length() < int(_file_cfg().get("name_length", 8)):
				var u := (event as InputEventKey).unicode
				if u == 0:
					var ks := OS.get_keycode_string(key)
					u = ks.unicode_at(0) if ks.length() == 1 else (0x20 if key == KEY_SPACE else 0)
				if u >= 0x20 and u <= 0x7A:
					_typed += char(u).to_upper()
					_refresh()
		"load":
			if esc:
				_show_menu()
				return
			for l in _load_letters():
				if String(l).unicode_at(0) == key:
					_fn_kept = true
					load_requested.emit(l)
					return
		"save":
			if esc:
				_show_menu()
				return
			for l in LETTERS:
				if String(l).unicode_at(0) == key:
					save_failed = false
					save_requested.emit(l)
					_note.text = "COULDN'T SAVE THE GAME." if save_failed else "GAME SAVED."
					_saved = not save_failed
					_show_menu()
		"learn":
			var words := _learn_menu()
			var word := ""
			if enter:
				word = words[EclVM.menu_lit(words.size())]
			elif key == KEY_PAGEDOWN or key == KEY_PAGEUP:
				word = "NEXT" if key == KEY_PAGEDOWN else "PREV"     # as the camp's lists (main chat 92)
			else:
				for w in words:
					if String(w).unicode_at(0) == key:
						word = w
			if up or down:
				# Home / End move the light on the page and wrap on it, never scrolling (the list routine 0x2D594,
				# called from 0x271EF for LEARN as for the camp's lists; main chat 156, DOSBox: the camp's MEMORIZE).
				var vis: Array = []
				var rows := _learn_rows()
				for r in range(_top, mini(_top + LEARN_PAGE, rows.size())):
					if rows[r][1] >= 0:
						vis.append(rows[r][1])
				if not vis.is_empty():
					var k := vis.find(_cursor)
					if k < 0:
						_cursor = vis[0] if down else vis[vis.size() - 1]
					else:
						_cursor = vis[posmod(k + (1 if down else -1), vis.size())]
				_refresh()
			elif key == KEY_COMMA or key == KEY_PERIOD:
				EclVM.menu_step(words.size(), -1 if key == KEY_COMMA else 1)
				_refresh()
			elif word in ["NEXT", "PREV"] and word in words:
				_pick = words.find(word)
				_learn_page(1 if word == "NEXT" else -1)
			elif word == "LEARN":
				_who().learn_spell(_list[_cursor])
				_note.text = "%s LEARNS %s." % [_who().name, spells.names[_list[_cursor]].to_upper()]
				_after_train_step()
		"knight_order":
			var kw := _knight_words()
			if key == KEY_LEFT or key == KEY_RIGHT or key == KEY_COMMA or key == KEY_PERIOD:
				EclVM.menu_step(kw.size(), -1 if key in [KEY_LEFT, KEY_COMMA] else 1)
				_refresh()
			elif "CHANGE" in kw and (key == KEY_C or (enter and kw[EclVM.menu_lit(kw.size())] == "CHANGE")):
				KnightOrder.apply(_who(), game_path)
				_who().recalculate(types)
				_show_menu()
			elif key == KEY_E or esc or (enter and kw[EclVM.menu_lit(kw.size())] == "EXIT"):
				_show_menu()
		"change_class":
			if (up or down) and not _classes.is_empty():
				_cursor = posmod(_cursor + (1 if down else -1), _classes.size())
				_refresh()
			elif key == KEY_LEFT or key == KEY_RIGHT or key == KEY_COMMA or key == KEY_PERIOD:
				EclVM.menu_step(CHANGE_MENU.size(), -1 if key in [KEY_LEFT, KEY_COMMA] else 1)
				_refresh()
			elif key == KEY_S or (enter and EclVM.menu_lit(CHANGE_MENU.size()) == 0):
				_change_class_to(_cursor)
			elif key == KEY_E or esc or (enter and EclVM.menu_lit(CHANGE_MENU.size()) == 1):
				_show_menu()
		"add_from":
			var words := _add_words()
			var word := ""
			if enter:
				word = words[EclVM.menu_lit(words.size())]
			elif esc:
				word = String(_add_cfg().get("exit", "EXIT"))
			elif key == KEY_LEFT or key == KEY_RIGHT or key == KEY_COMMA or key == KEY_PERIOD:
				EclVM.menu_step(words.size(), -1 if key in [KEY_LEFT, KEY_COMMA] else 1)
				_refresh()
			else:
				for w in words:
					if String(w).unicode_at(0) == key:
						word = w
						break
			if word != "":
				_add_source(word)
		"add":
			var words := _add_menu()
			var lit: String = String(words[EclVM.menu_lit(words.size())]).strip_edges()
			var page := ""
			if key == KEY_PAGEDOWN or key == KEY_N or (enter and lit == "NEXT"):
				page = "NEXT"
			elif key == KEY_PAGEUP or key == KEY_P or (enter and lit == "PREV"):
				page = "PREV"
			if page != "":
				if words.has(page):
					# The word's letter lights it (DOSBox, Combat Chat 147, lab combat147/p175 k2: N, then the last page's
					# ADD PREV EXIT with PREV lit; P back: NEXT lit).
					if key in [KEY_N, KEY_P]:
						_pick = words.find(page)
					_add_page(page == "NEXT")
			elif (up or down) and _add_count() > 0:
				_add_line(down)
				_refresh()
			elif key == KEY_LEFT or key == KEY_RIGHT or key == KEY_COMMA or key == KEY_PERIOD:
				EclVM.menu_step(words.size(), -1 if key in [KEY_LEFT, KEY_COMMA] else 1)
				_refresh()
			elif (key == KEY_A or (enter and lit == "ADD")) and not _add_cfg().is_empty():
				_add_file(_cursor)
			elif key == KEY_A or (enter and lit == "ADD"):
				# Main chat 102 (DOSBox): the list stays open, the added one marked "* NAME" and still lit;
				# ADD on an added one does nothing. Main chat 104 (DOSBox, GAME.OVR 0x1CB26-0x1CBF5; checks 395, 396,
				# 399): a player character joins while fewer than six are in the party, an NPC while fewer than
				# eight in all; the list stays open when no one is left waiting.
				if not roster.is_empty() and not _added[_cursor] and _room_for(roster[_cursor]):
					party.append(roster[_cursor])
					_added[_cursor] = true
					_sel = party.size() - 1      # lab: the one added is chosen
				# Main chat 103 (DOSBox, check 344's own keys): the ADD that fills the party (six) closes it too.
				if _player_characters() >= 6 or party.size() >= 8:
					_close_add()
				else:
					_refresh()
			elif key == KEY_E or esc or (enter and lit == "EXIT"):
				_close_add()


# --- ADD's page (P175) --------------------------------------------------------------------------
# Both games' ADD list is their vertical menu over rows 2-22 (Talonius' Curse chargen.pas AddCharacterMenu and menucore.pas
# MenuVertical (1, 2, 38, 22), Pool v1.3's the same; read only): 21 names a page; NEXT while names lie below the page, PREV
# while the page isn't the first (Curse: ADD NEXT PREV EXIT; Pool: ADD EXIT NEXT PREV); NEXT / PREV (N, P, PgDn, PgUp) turn
# a page keeping the light's row, the last page showing the list's last 21; Home / End move the light on the page and wrap
# on it (and at the list's end), never turning the page.
const ADD_PAGE := 21
var _add_top := 0


func _add_menu() -> Array:
	var base: Array = _add_cfg().get("list_menu", ["ADD", "EXIT"])
	var paging: Array = []
	if _add_count() - ADD_PAGE > _add_top:
		paging.append("NEXT")
	if _add_top > 0:
		paging.append("PREV")
	if _add_cfg().is_empty():
		return base + paging
	return base.slice(0, base.size() - 1) + paging + [base[base.size() - 1]]


func _add_line(down: bool) -> void:
	var n := _add_count()
	if down:
		_cursor += 1
		if _cursor > _add_top + ADD_PAGE - 1 or _cursor > n - 1:
			_cursor = _add_top
	else:
		_cursor -= 1
		if _cursor < _add_top:
			_cursor = _add_top + ADD_PAGE - 1
		if _cursor > n - 1:
			_cursor = n - 1


func _add_page(down: bool) -> void:
	var at := _cursor - _add_top
	if down:
		_add_top = mini(_add_top + ADD_PAGE, maxi(_add_count() - ADD_PAGE, 0))
	else:
		_add_top = maxi(_add_top - ADD_PAGE, 0)
	_cursor = clampi(_add_top + at, 0, maxi(_add_count() - 1, 0))
	_refresh()


## The party's player characters (record 0x84 below 0x80; a hired NPC doesn't count: GAME.OVR 0x1CB5C).
func _player_characters() -> int:
	var n := 0
	for m in party:
		if (m as PartyMember).npc < 0x80:
			n += 1
	return n


## ADD's room (GAME.OVR 0x1CB74): a player character while fewer than six, an NPC while fewer than eight in all.
func _room_for(m: PartyMember) -> bool:
	return _player_characters() < 6 if m.npc < 0x80 else party.size() < 8


## Leaves ADD's list: the added ones leave the waiting list (main chat 102).
func _close_add() -> void:
	if not _add_cfg().is_empty():
		for i in _files.size():
			if i < _added.size() and _added[i] and _files[i].has("member"):
				roster.erase(_files[i].member)
		_files = []
		_added = []
		_show_menu()
		return
	for i in range(roster.size() - 1, -1, -1):
		if i < _added.size() and _added[i]:
			roster.remove_at(i)
	_added = []
	_show_menu()


# --- ADD from where (Curse; main chat 183) ---------------------------------------------------

## Another game's save folder for ADD (P166, the Lead's answer 08:45: ADD > POOL finds Pool's characters where they are,
## with no copying): the folder the library finds for game `id` (its settings path, the library folder, beside GBR),
## then its own .CFG's save folder; "" when there's none.
func _other_game_saves(id: String) -> String:
	if id == "" or OriginalBugs.lab_run():     # the checks compare with the original's list: its own folder only
		return ""
	var config := ConfigFile.new()
	config.load(GameData.SETTINGS_PATH)
	for g in GameLibrary.supported_games():
		if String(g.get("id", "")) == id:
			var path := GameLibrary.find_folder(g, config)
			return GameData.save_folder(path, g) if path != "" else ""
	return ""


func _add_cfg() -> Dictionary:
	return GameData.game().get("party_add", {})


func _add_words() -> Array:
	var out: Array = []
	for s in _add_cfg().get("sources", []):
		out.append(String(s.word))
	out.append(String(_add_cfg().get("exit", "EXIT")))
	return out


func _add_count() -> int:
	return _files.size() if not _add_cfg().is_empty() else roster.size()


func _add_name(i: int) -> String:
	return String(_files[i].shown) if not _add_cfg().is_empty() else roster[i].name


## The source picked at ADD FROM WHERE?: its list, or back to the menu when it is empty (the original: LoadCharlist
## found nothing) or on EXIT / Esc.
func _add_source(word: String) -> void:
	var src := {}
	for s in _add_cfg().get("sources", []):
		if String(s.word) == word:
			src = s
	_files = _scan_source(src) if not src.is_empty() else []
	if _files.is_empty():
		_show_menu()
		return
	_cursor = 0
	_add_top = 0
	_pick = 0
	_added = []
	_added.resize(_files.size())
	_added.fill(false)
	_mode = "add"
	_refresh()


## The save folder's files of the source's kinds (LoadCharlist's scan): each kind's files sorted by name (DOSBox's
## order), the right size, not an NPC's (the npc byte over 0x7F), not named as a member. The first source (the game's
## own) also lists ours' removed members still waiting, in a game without character files (Curse writes .GUY files).
func _scan_source(src: Dictionary) -> Array:
	var out: Array = []
	var members := {}
	for m in party:
		members[(m as PartyMember).name.left(15)] = true
	var folders := [GameData.save_folder(game_path)]     # the game's save folder (main chat 204, P165)
	var other := _other_game_saves(String(src.get("also_game", "")))
	if other != "" and other.simplify_path() != String(folders[0]).simplify_path():
		folders.append(other)
	var listed := {}     # the file names listed (P166: one copied into this game's folder too is listed from there)
	for sc in src.get("scan", []):
		for saves in folders:
			for f in GameData.list_files(saves, String(sc.ext)):
				if listed.has(f):
					continue
				var path := GameData.real_path(String(saves).path_join(f))
				var d := GameData.read_bytes(path)
				if d.size() != int(sc.size):
					continue
				var name := ""
				if sc.has("cname"):
					var at := String(sc.cname).hex_to_int()
					for i in 16:
						if at + i >= d.size() or d[at + i] == 0:
							break
						name += char(d[at + i])
				else:
					for i in mini(d[0], 15):
						name += char(d[1 + i])
				if sc.has("npc") and d[String(sc.npc).hex_to_int()] > 0x7F:
					continue
				if members.has(name.left(15)):
					continue
				var shown := name
				if sc.has("note") and f.get_basename().length() == 8:
					shown = name.rpad(15) + String(sc.note) + f[6]
				listed[f] = true
				out.append({"name": name, "shown": shown, "path": path, "import": String(src.get("import", ""))})
	var first: Array = _add_cfg().get("sources", [])
	if not first.is_empty() and src == first[0] and OriginalSave.char_file_ext() == "":
		for m in roster:
			if not members.has((m as PartyMember).name.left(15)):
				out.append({"name": m.name, "shown": m.name, "path": "", "import": "", "member": m})
	return out


func _add_member(e: Dictionary) -> PartyMember:
	if e.has("member"):
		return e.member
	match String(e.import):
		"pool":
			# LoadChar's RecalcStats ends the import too: the AC counts Dexterity at once (main chat 245, P179, check
			# 1270: DURGIN, DEX 17, AC 7 in the original's party list after ADD; ours showed the record's 10 till walking).
			var pm := PoolImport.member(e.path, party.size(), game_path)
			if pm != null and types != null:
				pm.recalculate(types)
			return pm
		"":
			# The original works the record out again as it loads (LoadChar; main chat 184, check 687: a .GUY's member
			# kept its saved THAC0, AC and damage bytes without its readied items' share).
			var m := PartyMember.load_files(e.path, e.path)
			if m != null and types != null:
				m.recalculate(types)
			return m
		"hillsfar":
			return HillsfarImport.member(e.path, party.size(), game_path, tables, spells, types, _rng)
		"curse":
			# Silver Blades' ADD, CURSE (main chat 254: CurseImport works the THAC0 and AC out itself, as DOSBox's import did).
			return CurseImport.member(e.path, party.size())
	return null


## The joiner's place number (AddCharToParty, Talonius' Curse saveload.pas, read only; DOSBox, checks 699-702): the
## lowest of 0-7 no member holds, in the game record (game.json party_add "place_at"; Curse's order number 0x143).
func _join_number(m: PartyMember) -> void:
	var at := String(_add_cfg().get("place_at", "")).hex_to_int()
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if at <= 0 or g.size() <= at:
		return
	var used := {}
	for p in party:
		var pg: PackedByteArray = (p as PartyMember).get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		if pg.size() > at:
			used[pg[at]] = true
	var n := 0
	while n < 8 and used.has(n):
		n += 1
	g = g.duplicate()
	g[at] = n
	m.set_meta(PartyMember.GAME_RECORD_META, g)


## ADD on a listed file (AddCharacterMenu): an empty party takes anyone; else the one joins unless already in the party
## (name and random id), there is no room (six player characters, eight in all), or one of the three refusals holds.
## The list closes once six player characters or eight in all are in the party.
func _add_file(i: int) -> void:
	if i >= _files.size() or _added[i]:
		return
	var m := _add_member(_files[i])
	if m == null:
		return
	if m.has_meta("join_note"):
		# The Hillsfar merge's GivePlatinum to an overloaded member (PrintBottomLine: green, a pause, cleared).
		await _say_24(String(m.get_meta("join_note")), GameScreen.GREEN, false, float(_add_cfg().get("pause_per_speed", 0.1)))
		m.remove_meta("join_note")
	if party.is_empty():
		_join_number(m)
		party.append(m)
		_added[i] = true
		_sel = 0
		_refresh()
		return
	var players := 0
	var rangers := 0
	var dup := false
	for p in party:
		var q := p as PartyMember
		if q.name == m.name and q.raw[0xAB] == m.raw[0xAB]:
			dup = true
			break
		if q.npc < 0x80:
			players += 1
		if q.level_in(4) > 0:
			rangers += 1
		if _is_evil(q):
			_add_evil = true
		if q.level_in(3) > 0:
			_add_paladin = q.name
	var max_rangers := int(_add_cfg().get("max_rangers", 3))
	var room := players < 6 if m.npc < 0x80 else party.size() < 8
	var paladin_no := m.level_in(3) > 0 and _add_evil
	var ranger_no := m.level_in(4) > 0 and rangers >= max_rangers
	var evil_no := _is_evil(m) and _add_paladin != ""
	if not dup and room and not paladin_no and not ranger_no and not evil_no:
		_join_number(m)
		party.append(m)
		_added[i] = true
		_sel = party.size() - 1
		if m.npc < 0x80:
			players += 1
		_refresh()
	else:
		# Curse's bottom-line note: green, a pause of the game speed x 100 ms (Talonius' Curse PauseOnly), cleared.
		var per := float(_add_cfg().get("pause_per_speed", 0.1))
		if paladin_no:
			await _say_24(String(_add_cfg().get("refuse_paladin", "")), GameScreen.GREEN, true, per)
		elif ranger_no:
			await _say_24(String(_add_cfg().get("refuse_rangers", "")), GameScreen.GREEN, false, per)
		elif evil_no:
			await _say_24(String(_add_cfg().get("refuse_evil", "%s")) % _add_paladin, GameScreen.GREEN, false, per)
	if players > 5 or party.size() > 7:
		_close_add()


## Evil: lawful, neutral or chaotic evil (the record's alignment 2, 5 or 8).
static func _is_evil(m: PartyMember) -> bool:
	return m.raw.size() > 0xA0 and (m.raw[0xA0] + 1) % 3 == 0


## Silver Blades' PICK CHARACTER (game.json party_menu "pick_character": the functions that ask it; Talonius' Silver
## Blades viewchar.pas PickCharacter and chargen.pas, read only; DOSBox main chat 255, lab data/c255/sbl255/tr/pick*.png):
## row 24 "PICK CHARACTER" (magenta) SELECT EXIT, SELECT lit; the arrow keys (and Home / End) change the lit member;
## SELECT runs the function on him, EXIT or Esc goes back to the menu. Main chat 253's and 256's request.
var _picking := ""     # the function waiting for PICK CHARACTER's SELECT
var _picked := false   # PICK CHARACTER answered: _function runs the function itself
const PICK_MENU := ["SELECT", "EXIT"]


## Death Knights' PICK CHARACTER offers SELECT alone, Esc backs out (party_menu pick_select_only; DOSBox lab combat224
## f/t50, t62; Pools viewchar.pas PickCharacter: selectMenu, read only).
func _pick_words() -> Array:
	return ["SELECT"] if bool(_menu_cfg().get("pick_select_only", false)) else PICK_MENU
const VERTICAL_MENU := ["SELECT "]     # the header's trailing space lit too (DOSBox tr1_00136: column 24)


func _asks_pick(item: String) -> bool:
	return not _picked and item in (_menu_cfg().get("pick_character", []) as Array) and not party.is_empty()


func _function(item: String) -> void:
	if _asks_pick(item):
		_picking = item
		_mode = "pick"
		EclVM.menu_hl = 0
		_refresh()
		return
	_picked = false
	if item != "" and item == String(_menu_cfg().get("change_class", "")):
		_change_class()
		return
	if item != "" and item == String(_menu_cfg().get("import_item", "")):
		# The ADD list of the import's source at once (P166 (2)): as ADD > POOL, back to the menu after.
		_add_evil = false
		_add_paladin = ""
		_files = []
		_pick = 0
		_add_source(String(_menu_cfg().get("import_source", "")))
		return
	match item:
		"CREATE NEW CHARACTER":
			if game_path != "":
				_create()
		"DROP CHARACTER":
			# The original drops the last one too (main chat 103, DOSBox at 3:11: REMOVE x5, DROP, YES, YES: empty).
			if not party.is_empty():
				_pick = 1
				_mode = "confirm_drop"
				_refresh()
		"MODIFY CHARACTER":
			if _who() != null and game_path != "":
				if not CharacterModify.allowed(_who()):
					# GAME.OVR 0x1BA25: experience (record +0xAC) above 0: "<name> can't be modified." as a row-24 note.
					# Curse: a starting experience and no change of class (CharacterModify.allowed; main chat 205).
					_say_24("%s CAN'T BE MODIFIED." % _who().name)
				else:
					_modify()
		"TRAIN CHARACTER":
			_train()
		"VIEW CHARACTER":
			if _who() != null:
				_sheet.open(party, "PARTY", _sel, false, 0, true)
				_sheet.no_use = true     # the hall's VIEW: no USE (CharacterSheet.no_use)
		"ADD CHARACTER TO PARTY":
			if not _add_cfg().is_empty():
				_add_evil = false
				_add_paladin = ""
				_files = []
				_pick = 0
				_mode = "add_from"
				_refresh()
			elif not roster.is_empty():
				_cursor = 0
				_add_top = 0
				_pick = 0
				_added = []
				_added.resize(roster.size())
				_added.fill(false)
				_mode = "add"
				_refresh()
		"REMOVE CHARACTER FROM PARTY":
			# The original removes the last one too (main chat 103, DOSBox at 3:11: REMOVE x6 empties the party).
			if not party.is_empty() and OriginalSave.char_file_ext() != "":
				# Curse (main chat 184; Talonius' Curse chargen.pas, read only): a player character is written to its own
				# file and leaves; an NPC is offered DROP instead.
				if party[_sel].npc < 0x80:
					_to_file(party[_sel], "remove")
				else:
					_function("DROP CHARACTER")
			elif not party.is_empty():
				roster.append(party[_sel])
				party.remove_at(_sel)
				# Chat 88 (DOSBox): as after DROP, the member before the removed one is lit.
				_sel = clampi(_sel - 1, 0, maxi(party.size() - 1, 0))
				_show_menu()
		"LOAD SAVED GAME":
			if _load_letters().is_empty():
				return     # the original's LoadGame: no saved game, back to the menu without a word
			_mode = "load"
			_refresh()
		"SAVE CURRENT GAME":
			if SaveListScreen.on() and game_path != "":
				_open_save_list()
			else:
				_mode = "save"
				_refresh()
		"BEGIN ADVENTURING":
			if not party.is_empty() and not game_won:
				visible = false
				closed.emit()
		"EXIT TO DOS":
			_pick = 1
			_mode = "quit"
			_refresh()
