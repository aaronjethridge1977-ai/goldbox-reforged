class_name CharacterCreator
extends Control
## CREATE NEW CHARACTER, as the original plays it (see CreationRules for the rules):
##   race, sex, class, alignment: framed lists from row 2, column 3 (the current line white,
##     the rest green), " EXIT" on row 24; Up/Down and Enter, Esc back to the hall;
##   the rolled character on the view page with its portrait, "KEEP THIS CHARACTER? YES NO"
##     (No rolls again);
##   "CHARACTER NAME:" (up to 15 letters), then the portrait: HEAD BODY KEEP.
##   then the combat icon (IconEditor).
## Curse's (CurseCreation; main chat 187, DOSBox lab data/c187/cr): each list titled on row 2 (PICK RACE ...), its entries
##   from row 3 with the lit one in inverse, SELECT EXIT below (SELECT lit); the roll trained as far as it reaches,
##   "REROLL STATS? YES NO" (NO lit; Y rolls again); the name; no portrait; the combat icon; "SAVE <NAME>? YES NO" (NO
##   lit): YES writes <NAME>.GUY (the hall's created), NO discards it.

signal created(member: PartyMember)
signal cancelled

var game_path := ""
var tables: ClassTables
var spells: SpellTable
var types: ItemTypes

var _rules: CreationRules
var _screen: GameScreen
var _rng := RandomNumberGenerator.new()
var _stage := "race"
var _items: Array = []        # [label, value] of the list on screen
var _sel := 0
var _race := 0
var _sex := 0
var _class := 0
var _record := PackedByteArray()
var _member: PartyMember
var _name := ""
var _head := 0
var _body := 0
static var _pictures := {}    # "path:HEAD:id" -> Image
var _icons: IconEditor


func open(path: String) -> void:
	game_path = path
	_rules = CreationRules.shared(path)
	_rng.randomize()
	# Lab, 2026-11-13: the original starts every new character on the first head and body,
	# whatever the character before it picked.
	_head = 0
	_body = 0
	ShopScreen._fill(self, 0)
	if _screen == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_screen = GameScreen.new()
		ShopScreen._fill(_screen, 0)
		add_child(_screen)
	visible = true
	_show_list("race")


func _show_list(stage: String) -> void:
	_stage = stage
	_items = []
	match stage:
		"race":
			for r in CreationRules.race_choices():
				_items.append([_rules.race_name(r), r])
		"sex":
			_items = [["MALE", 0], ["FEMALE", 1]]
		"class":
			for c in _rules.classes_for(_race):
				_items.append([_rules.class_name_of(c), c])
		"align":
			for a in _rules.alignments_for(_class):
				_items.append([PartyMember.ALIGNMENTS[a], a])
	_sel = 0
	_draw()


func _choose(value: int) -> void:
	match _stage:
		"race":
			_race = value
			_show_list("sex")
		"sex":
			_sex = value
			_show_list("class")
		"class":
			_class = value
			_show_list("align")
		"align":
			if CurseCreation.active():
				_record = CurseCreation.start_record(_rules, _race, _sex, _class, value, _rng)
				_reroll()
				return
			_record = _rules.start_record(_race, _sex, _class, value, _rng)
			if matched_portraits():
				_match_portrait()
			_reroll()


# ---------------------------------------------------------------- matched portraits (QoL)

const SETTINGS_KEY := "matched_portraits"


## SETTINGS: PORTRAITS MATCHED (an addition, on unless turned off) or ORIGINAL (every new
## character starts on the first head and body, as the original's).
static func matched_portraits() -> bool:
	var c := ConfigFile.new()
	if c.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(c, SETTINGS_KEY, true))


static func save_matched_portraits(on: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, SETTINGS_KEY, on)
	c.save(GameData.SETTINGS_PATH)


## Starts the portrait on a head and body that fit the character's sex, race and class
## (PoolRadPortraits' tags; a random one among equally good fits). H and B still cycle
## through every picture.
func _match_portrait() -> void:
	var sex := "F" if _sex == 1 else "M"
	var race := _rules.race_name(_race).strip_edges().to_upper()
	var classes := _rules.class_name_of(_class).strip_edges().to_upper().split("/")
	var heads: Array = []
	var best := -1
	for i in PoolRadPortraits.HEADS:
		var t: Dictionary = PoolRadPortraits.HEADS[i]
		var score := (4 if t.sex == sex else (2 if t.sex == "" else 0)) + (2 if race in t.races else 0)
		if score > best:
			best = score
			heads = []
		if score == best:
			heads.append(i)
	var bodies: Array = []
	best = -1
	for i in PoolRadPortraits.BODIES:
		var t: Dictionary = PoolRadPortraits.BODIES[i]
		var fit := 0
		for c in classes:
			if c in t.classes:
				fit += 1
		var score := fit * 4 + (2 if t.sex == sex else (1 if t.sex == "" else 0))
		if score > best:
			best = score
			bodies = []
		if score == best:
			bodies.append(i)
	_head = int(heads[_rng.randi_range(0, heads.size() - 1)]) - 1
	_body = int(bodies[_rng.randi_range(0, bodies.size() - 1)]) - 1


func _reroll() -> void:
	if CurseCreation.active():
		_member = CurseCreation.roll(_rules, _record, tables, spells, types, _rng, game_path)
		_stage = "keep"
		EclVM.menu_hl = 1     # REROLL STATS? is a YesNoMenu: NO lit, and the icon editor's menu after lights its 2nd word
		_draw()
		return
	_rules.roll(_record, _rng)
	_member = _rules.member(_record, tables, spells, types)
	_stage = "keep"
	_draw()


## EXIT (Esc / E) at any of the four lists leaves for the hall menu, as the original (main chat 101,
## DOSBox: not a step back to the list before).
func _back() -> void:
	visible = false
	cancelled.emit()


func _finish() -> void:
	if CurseCreation.active():
		CurseCreation.finish(_member, _name)
		if _icons == null:
			_icons = IconEditor.new()
			add_child(_icons)
		_icons.open(game_path, _member)
		await _icons.finished
		_member.recalculate(types)
		_stage = "save"
		_draw()
		# The original asks over the icon page, blacked (main chat 188, DOSBox: lab data/c188/cr/a11.png).
		_icons.backdrop(String(CurseCreation.cfg().get("save_prompt", "SAVE %s?")) % _member.name)
		return
	var d := _member.to_record()
	d[0] = _name.length()
	for i in 15:
		d[1 + i] = _name.unicode_at(i) if i < _name.length() else 0
	d[0xBB] = _head + 1
	d[0xBC] = _body + 1
	var m := _rules.member(d, tables, spells, types)
	# Last, as in the original: the combat icon.
	if _icons == null:
		_icons = IconEditor.new()
		add_child(_icons)
	_icons.open(game_path, m)
	await _icons.finished
	m.recalculate(types)
	m.refresh_load_word()     # creation (GAME.OVR 0x1C22C)
	visible = false
	created.emit(m)


# ---------------------------------------------------------------- drawing

func _frame(g: GameScreen) -> void:
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)


func _draw() -> void:
	var g := _screen
	g.clear()
	if _stage in ["race", "sex", "class", "align"] and CurseCreation.active():
		_frame(g)
		g.text(1, 2, String(CurseCreation.cfg().get("titles", {}).get(_stage, "")), MAGENTA)
		for i in _items.size():
			var s := String(_items[i][0])
			if i == _sel and GameScreen.inverse_highlight():
				g.text_inverse(3, 3 + i, s, GameScreen.WHITE)
			else:
				g.text(3, 3 + i, s, GameScreen.WHITE if i == _sel else GameScreen.GREEN)
		g.menu_line(24, ["SELECT", "EXIT"], 0, 0)
		g.update()
		return
	if _stage in ["race", "sex", "class", "align"]:
		_frame(g)
		for i in _items.size():
			g.text(3, 2 + i, String(_items[i][0]), GameScreen.WHITE if i == _sel else GameScreen.GREEN)
		g.text(1, 24, "EXIT", GameScreen.WHITE)
		g.update()
		return
	draw_sheet(g, _member, _portrait() if CurseCreation.portraits() else null)
	match _stage:
		"keep" when CurseCreation.active():
			var q := String(CurseCreation.cfg().get("reroll", "REROLL STATS?"))
			g.text(0, 24, q, MAGENTA)
			g.menu_line(24, ["YES", "NO"], q.length() + 1, 1)
		"save":
			var q := String(CurseCreation.cfg().get("save_prompt", "SAVE %s?")) % _member.name
			g.text(0, 24, q, MAGENTA)
			g.menu_line(24, ["YES", "NO"], q.length() + 1, 1)
		"keep":
			g.text(0, 24, "KEEP THIS CHARACTER?", MAGENTA)
			g.menu_line(24, ["YES", "NO"], 21)
		"name":
			g.text(0, 24, "CHARACTER NAME:", MAGENTA)
			g.text(16, 24, _name, GameScreen.WHITE)
		"portrait":
			# The original shows this menu with the colours turned round: hot letters green.
			var c := 0
			for w in ["HEAD", "BODY", "KEEP"]:
				g.text(c, 24, w.substr(0, 1), GameScreen.GREEN)
				g.text(c + 1, 24, w.substr(1), GameScreen.WHITE)
				c += w.length() + 1
	g.update()


const MAGENTA := 13


static func _picture(game_path: String, prefix: String, id: int) -> Image:
	var key := "%s:%s:%d" % [game_path, prefix, id]
	if _pictures.has(key):
		return _pictures[key]
	var img: Image = null
	for n in range(1, 9):
		var dax := DaxFile.open(game_path.path_join("%s%d.DAX" % [prefix, n]))
		if dax != null and dax.blocks.has(id):
			var pic := EgaPicture.decode_any(dax.blocks[id])
			if pic != null and not pic.frames.is_empty():
				img = pic.frames[0].duplicate()
				img.convert(Image.FORMAT_RGBA8)
				break
	_pictures[key] = img
	return img


func _portrait() -> Image:
	return portrait_for(game_path, _head, _body)


## A character's portrait: head choice (record 0xBB, 1-based) over body choice (0xBC).
static func portrait_for(game_path: String, head: int, body: int) -> Image:
	var rules := CreationRules.shared(game_path)
	var img := Image.create(88, 88, false, Image.FORMAT_RGBA8)
	img.fill(Color.BLACK)
	var h := _picture(game_path, "HEAD", rules.head_id(head))
	var b := _picture(game_path, "BODY", rules.body_id(body))
	if h != null:
		img.blit_rect(h, Rect2i(Vector2i.ZERO, h.get_size()), Vector2i(0, 0))
	if b != null:
		img.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(0, 40))
	return img


## The original's character page (as creation shows it): the frame with the portrait's
## own frame at the top right (columns 27-39, rows 0-12), labels white, values green.
static func draw_sheet(g: GameScreen, m: PartyMember, portrait: Image, highlight: int = -1) -> void:
	var framed := CurseCreation.portraits()     # Curse's page has no portrait frame (DOSBox, lab data/c187/cr a07)
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 23, 22)
	if framed:
		for c in range(27, 40):
			g.tile(c, 12, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
		if r < 12 and framed:
			g.tile(27, r, 21)
	var corners := [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]
	if framed:
		corners += [Vector2i(27, 0), Vector2i(27, 12), Vector2i(39, 12)]
	for p in corners:
		g.tile(p.x, p.y, 20)
	if portrait != null:
		g.img.blit_rect(portrait, Rect2i(0, 0, 88, 88), Vector2i(224, 8))
	var W := GameScreen.WHITE
	var G := GameScreen.GREEN
	if m.name != "":
		g.text(1, 1, m.name, GameScreen.CYAN)
	g.text(1, 3, "%s %s AGE %d" % [m.gender, m.race, m.age], W)
	g.text(1, 4, m.alignment, W)
	g.text(1, 5, m.char_class.replace("MAGE", "MAGIC-USER"), W)
	var names := ["STR", "INT", "WIS", "DEX", "CON", "CHA"]
	for i in 6:
		var v := str(m.stats[i])
		if i == 0 and m.stats[0] == 18 and m.strength_exceptional > 0:
			v += "(%02d)" % (m.strength_exceptional % 100)
		g.text(1, 7 + i, names[i], G)
		g.text(5, 7 + i, v, MAGENTA if highlight == i else G)
	var coins: Array = CurseCreation.cfg().get("money_names", [])
	if coins.is_empty():
		g.text(16, 7, "GOLD %d" % m.money[3], G)
	else:
		# Curse: each coin held, its name ending at column 19 (DOSBox a07: "PLATINUM 300" from column 12).
		var row := 7
		for i in range(coins.size() - 1, -1, -1):
			if m.money[i] > 0:
				var w := String(coins[i])
				g.text(20 - w.length(), row, "%s %d" % [w, m.money[i]], G)
				row += 1
	var levels := PackedStringArray()
	for c in m.class_indices():
		levels.append(str(m.level_in(c)))
	g.text(1, 15, "LEVEL", W)
	g.text(7, 15, "/".join(levels), W)
	g.text(17, 15, "EXP", W)
	g.text(21, 15, str(m.experience), W)
	g.text(1, 17, "AC", W)
	g.text(4, 17, str(m.ac), G)
	g.text(9, 17, "THAC0", W)
	g.text(15, 17, str(m.thac0), G)
	g.text(22, 17, "ENCUMBRANCE", W)
	g.text(34, 17, str(m.encumbrance()), G)
	g.text(1, 18, "HP", W)
	g.text(4, 18, str(m.hp), MAGENTA if highlight == 6 else G)
	g.text(8, 18, "DAMAGE", W)
	g.text(15, 18, PartyMember.dice_text(m.damage), G)
	g.text(25, 18, "MOVEMENT", W)
	g.text(34, 18, str(m.movement), G)
	g.text(1, 22, "STATUS", W)
	g.text(8, 22, m.status_name(), G)


# ---------------------------------------------------------------- keys

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.is_pressed() or (_icons != null and _icons.visible and not _icons.backdrop_on):
		return
	get_viewport().set_input_as_handled()
	var k := (event as InputEventKey).keycode
	match _stage:
		"race", "sex", "class", "align":
			# The original moves the choice with Home / End (wrapping); Up / Down too here
			# (ARROWS IN LISTS, as the party menu's lists; main chat 100).
			if k in [KEY_HOME, KEY_KP_7, KEY_UP]:
				_sel = (_sel + _items.size() - 1) % _items.size()
			elif k in [KEY_END, KEY_KP_1, KEY_DOWN]:
				_sel = (_sel + 1) % _items.size()
			elif k == KEY_ENTER or k == KEY_KP_ENTER or (k == KEY_S and CurseCreation.active()):
				_choose(int(_items[_sel][1]))
				return
			elif k == KEY_ESCAPE or k == KEY_E:
				_back()
				return
		"keep" when CurseCreation.active():
			# YesNoMenu, NO lit: Y rolls again, N (or Enter on NO) keeps.
			if k == KEY_Y:
				_reroll()
				return
			elif k in [KEY_N, KEY_ENTER, KEY_KP_ENTER]:
				_stage = "name"
				_name = ""
		"save":
			if k == KEY_Y:
				_icons.end_backdrop()
				visible = false
				created.emit(_member)
				return
			elif k in [KEY_N, KEY_ENTER, KEY_KP_ENTER]:
				_icons.end_backdrop()
				_back()
				return
		"keep":
			if k == KEY_Y:
				_stage = "name"
				_name = ""
			elif k == KEY_N:
				_reroll()
				return
		"name":
			if (k == KEY_ENTER or k == KEY_KP_ENTER) and _name.strip_edges() != "":
				_name = _name.strip_edges()
				if not CurseCreation.portraits():
					_finish()
					return
				_stage = "portrait"
			elif k == KEY_BACKSPACE:
				_name = _name.left(_name.length() - 1)
			elif _name.length() < 15:
				var u := (event as InputEventKey).unicode
				if u == 0:
					var ks := OS.get_keycode_string(k)
					u = ks.unicode_at(0) if ks.length() == 1 else (0x20 if k == KEY_SPACE else 0)
				if u >= 0x20 and u < 0x7F:
					_name += char(u).to_upper()
		"portrait":
			if k == KEY_H:
				_head = (_head + 1) % CreationRules.HEADS
			elif k == KEY_B:
				_body = (_body + 1) % CreationRules.BODIES
			elif k == KEY_K or k == KEY_ENTER:
				_finish()
				return
	_draw()
