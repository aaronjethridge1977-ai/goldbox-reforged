class_name Launcher
extends Control
## The game library, GBR's first screen (docs/launcher.md, Jeremy's decision 2026-12-02 11:10; his answers 11:50:
## going back restarts the program, the library shows even with one game found, a wrong version opens with a warning).
## P161 (Jeremy 2026-12-12, direction E: docs/design/p161/shelf-vga-E.html and README; main chat 254): a shelf in the
## Gold Box menus' look: a gold bevelled top bar (GOLD BOX REFORGED, the sort, the version); **your games** (found in
## the player's folders) as large cards, each with its title picture from the player's own copy (GameLibrary.art_for:
## nothing shipped), its name and "year · state"; **the rest of the Gold Box** as small text cards (title, series,
## year); the menu line at the bottom with the hot keys lit: PLAY (Enter, or a double click on a card), LOAD and NEW
## PARTY (both open the game's own start menu, which offers them), SORT (your games first, by year, by title, last
## played), SETTINGS (the folders and pictures, step 3), EXIT (Esc). The arrows move between your games' cards.

signal open_requested(id: String, path: String)

const DIM := Color(0.5, 0.5, 0.5)
const GOLD := Color("ffd75e")
const BEVEL_LIGHT := Color("e8c66a")
const BEVEL_DARK := Color("6b4a12")
const LIT_LIGHT := Color("fff1a8")
const LIT_DARK := Color("b8860b")
const INK := Color("f3ead2")
## The sorts SORT steps through: [label, GameLibrary column, descending].
const SORTS := [["your games first", "status", false], ["by year", "year", false], ["by title", "title", false],
	["last played", "last_played", true]]
const COLUMNS := ["title", "series", "year", "status", "last_played"]

var rows: Array = []
var sort_column := "status"
var sort_descending := false
var settings_path := GameData.SETTINGS_PATH

var _sort_index := 0
var _art_cache := {}         # id -> Image (null: none)
var _note: Label
var _sort_label: Label
var _mine_grid: GridContainer
var _rest_grid: GridContainer
var _mine: Array = []        # your games' rows as shown
var _cards: Array = []       # their card panels
var _chosen := -1            # the card lit
var _opening := false       # a game is opening (P162): no second open


## A run that names its game or its folder (the lab, the checks, the bot, the replays: any argument after `--`, or
## GBR_GAME, or --game=) skips the library and starts the game's scene as before.
static func skipped() -> bool:
	if not OS.get_cmdline_user_args().is_empty() or OS.get_environment("GBR_GAME") != "":
		return true
	for a in OS.get_cmdline_args():
		if String(a).begins_with("--game=") or String(a).begins_with("--game-path="):
			return true
	return false


## Opens game `id` from `path`: the game chosen for this process, "Last played" written, the game's scene.
func open_game(id: String, path: String) -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("launcher", "last_" + id, int(Time.get_unix_time_from_system()))
	config.save(settings_path)
	GameData.choose(id, path)
	# P162 (main chat 204, Jeremy): the game's loading (every picture and map, a few seconds in a debug build) froze the
	# library with no sign the double click took. Say so at once, take no more clicks, and draw that before the load.
	_opening = true
	var opening := "OPENING %s..." % String(GameData.game().get("title", id)).to_upper()
	if _note != null:
		_note.text = opening
	if is_inside_tree():
		mouse_filter = Control.MOUSE_FILTER_STOP
		_show_opening(opening)
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/main.tscn")


## P203 (Jeremy 2026-12-14, main chat 262): the small note alone didn't show the pick took, so players kept clicking.
## While the game loads the whole library dims under a veil that takes every click, OPENING <TITLE>... stands large in
## the centre, and the cursor is the busy one.
func _show_opening(text: String) -> void:
	var veil := ColorRect.new()
	veil.name = "OpeningVeil"
	veil.color = Color(0.0, 0.0, 0.0, 0.7)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.mouse_default_cursor_shape = Control.CURSOR_BUSY
	var l := _label(text, 48, GOLD)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	veil.add_child(l)
	add_child(veil)


## Back to the library from a game (Jeremy's answer 1 (a)): the program starts again with no game chosen, so nothing
## of one game carries into the next.
static func restart(tree: SceneTree) -> void:
	OS.create_process(OS.get_executable_path(), OS.get_cmdline_args())
	tree.quit()


func _ready() -> void:
	if skipped():
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
		return
	if not open_requested.is_connected(open_game):
		open_requested.connect(open_game)
	var version := str(ProjectSettings.get_setting("application/config/version", ""))     # as main's title
	if version != "":
		get_window().title = "%s %s" % [ProjectSettings.get_setting("application/config/name"), version]
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("070a1c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set("offset_" + ["left", "top", "right", "bottom"][side], 18 if side < 2 else -18)
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	# The top bar: the name, the sort, the version.
	var top := _bevel_panel(Color("1c1030"))
	box.add_child(top)
	var tb := HBoxContainer.new()
	tb.add_theme_constant_override("separation", 24)
	top.add_child(tb)
	var name := _label("GOLD BOX REFORGED", 30, GOLD)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb.add_child(name)
	_sort_label = _label("", 20, Color("8fd8ff"))
	tb.add_child(_sort_label)
	tb.add_child(_label(version, 20, Color("9aa6d8")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var shelf := VBoxContainer.new()
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf.add_theme_constant_override("separation", 12)
	scroll.add_child(shelf)
	shelf.add_child(_label("Your games", 24, GOLD))
	_mine_grid = GridContainer.new()
	_mine_grid.columns = 4
	_mine_grid.add_theme_constant_override("h_separation", 16)
	_mine_grid.add_theme_constant_override("v_separation", 16)
	shelf.add_child(_mine_grid)
	shelf.add_child(_label("The rest of the Gold Box", 22, Color("b4b9d8")))
	_rest_grid = GridContainer.new()
	_rest_grid.columns = 4
	_rest_grid.add_theme_constant_override("h_separation", 10)
	_rest_grid.add_theme_constant_override("v_separation", 10)
	shelf.add_child(_rest_grid)
	_note = _label("", 18, Color("9aa6d8"))
	box.add_child(_note)
	# The menu line, in the games' own style: the hot letters lit, each word a button for the mouse.
	var menu := _bevel_panel(Color("3a1414"))
	box.add_child(menu)
	var mb := HBoxContainer.new()
	mb.add_theme_constant_override("separation", 26)
	menu.add_child(mb)
	mb.add_child(_label("Choose a game:", 24, GOLD))
	for w in [["Play", 0, KEY_P], ["Load", 0, KEY_L], ["New party", 0, KEY_N], ["Sort", 1, KEY_O], ["Settings", 0, KEY_S],
			["Exit", 0, KEY_E]]:
		mb.add_child(_menu_word(String(w[0]), int(w[1]), int(w[2])))
	load_rows()


## A panel with the gold bevel (light top and left, dark bottom and right) round `fill`.
func _bevel_panel(fill: Color, light := BEVEL_LIGHT, dark := BEVEL_DARK, width := 4) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_border_width_all(width)
	sb.border_color = dark
	sb.border_blend = false
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	p.set_meta("light", light)
	p.draw.connect(func() -> void:     # the light edges over the dark (a bevel StyleBoxFlat can't draw alone)
		var s := p.size
		p.draw_rect(Rect2(0, 0, s.x, width), p.get_meta("light"))
		p.draw_rect(Rect2(0, 0, width, s.y), p.get_meta("light")))
	return p


func _label(text: String, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_shadow_color", Color.BLACK)
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


## A menu word: its hot letter gold, a click presses its key.
func _menu_word(word: String, hot: int, key: int) -> Control:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.scroll_active = false
	r.add_theme_font_size_override("normal_font_size", 24)
	r.add_theme_color_override("default_color", INK)
	r.text = "%s[color=#ffd75e]%s[/color]%s" % [word.left(hot), word[hot], word.substr(hot + 1)]
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	r.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_menu_key(key))
	return r


## Reads the list again (content, the folders, the settings).
func load_rows() -> void:
	rows = GameLibrary.entries(settings_path)
	refresh()
	_select_first_playable()


## Your games: those found in the player's folders (playable, another version, or found and not yet supported).
static func is_mine(r: Dictionary) -> bool:
	return String(r.status) in [GameLibrary.PLAYABLE, GameLibrary.WRONG_VERSION, GameLibrary.FOUND_UNSUPPORTED]


## The rows shown, sorted.
func shown_rows() -> Array:
	return GameLibrary.sorted_rows(rows, sort_column, sort_descending)


func refresh() -> void:
	if _mine_grid == null:
		return
	var chosen := _chosen_id()
	_sort_label.text = "Sort: %s" % String(SORTS[_sort_index][0])
	for g in [_mine_grid, _rest_grid]:
		for c in g.get_children():
			g.remove_child(c)
			c.queue_free()
	_mine = []
	_cards = []
	for r in shown_rows():
		if is_mine(r):
			_mine.append(r)
			var card := _big_card(r, _mine.size() - 1)
			_cards.append(card)
			_mine_grid.add_child(card)
		else:
			_rest_grid.add_child(_small_card(r))
	_chosen = -1
	for i in _mine.size():
		if String(_mine[i].id) == chosen:
			_choose(i)


## A large card: the title picture (the player's own copy), the name, "year · state".
func _big_card(r: Dictionary, index: int) -> PanelContainer:
	var card := _bevel_panel(Color("141a3c"))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(240, 150)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not _art_cache.has(r.id):
		_art_cache[r.id] = GameLibrary.art_for(r, settings_path)
	var im = _art_cache[r.id]
	if im != null:
		art.texture = ImageTexture.create_from_image(im)
	v.add_child(art)
	var t := _label(String(r.title).capitalize(), 22, INK)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var playable := String(r.status) == GameLibrary.PLAYABLE
	var state := "Playable" if playable else ("Another version" if String(r.status) == GameLibrary.WRONG_VERSION \
			else "Found · Coming soon")
	if playable and String(r.get("test", "")) != "":
		state = "Test · " + String(r.test)     # a test build's game (GameData.test_build; main chat 263)
	var s := _label("%s%s" % [(str(r.year) + " · ") if int(r.year) > 0 else "", state], 18,
			Color("7de07d") if playable else Color("f0b45a"))
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(s)
	if String(r.path) != "":
		card.tooltip_text = String(r.path)
	card.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_choose(index)
			if (e as InputEventMouseButton).double_click:
				_on_activated())
	return card


## A small text card: a game the player doesn't have (title, series, year).
func _small_card(r: Dictionary) -> PanelContainer:
	var card := _bevel_panel(Color("0f1430"), Color("4a5590"), Color("161c40"), 2)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	card.add_child(v)
	var t := _label(String(r.title).capitalize(), 16, Color("c8c0a0"))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	v.add_child(_label("%s · %s" % [String(r.series), str(r.year)] if int(r.year) > 0 else String(r.series), 16,
			Color("9aa6d8")))
	return card


## Lights card `i` (the lit card's bevel brighter, as the mockup's).
func _choose(i: int) -> void:
	if i < 0 or i >= _cards.size():
		return
	_chosen = i
	for k in _cards.size():
		var c: PanelContainer = _cards[k]
		var sb := c.get_theme_stylebox("panel") as StyleBoxFlat
		sb.border_color = LIT_DARK if k == i else BEVEL_DARK
		c.set_meta("light", LIT_LIGHT if k == i else BEVEL_LIGHT)
		c.queue_redraw()
	var r: Dictionary = _mine[i]
	_note.text = "%s: %s." % [String(r.title).capitalize(), String(r.status).to_lower()] if String(r.status) != GameLibrary.PLAYABLE \
			else "%s. Enter or P plays it." % String(r.title).capitalize()


func _chosen_id() -> String:
	return String(_mine[_chosen].id) if _chosen >= 0 and _chosen < _mine.size() else ""


func _select_first_playable() -> void:
	for i in _mine.size():
		if String(_mine[i].status) in [GameLibrary.PLAYABLE, GameLibrary.WRONG_VERSION]:
			_choose(i)
			return
	if not _mine.is_empty():
		_choose(0)
	else:
		_note.text = "No Gold Box game found yet: Settings (S) names your folders."


func _unhandled_input(event: InputEvent) -> void:
	if _opening or not (event is InputEventKey) or not event.pressed:
		return
	var k := (event as InputEventKey).keycode
	var cols := _mine_grid.columns if _mine_grid != null else 4
	if k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and not _cards.is_empty():
		var step := {KEY_LEFT: -1, KEY_RIGHT: 1, KEY_UP: -cols, KEY_DOWN: cols}[k] as int
		_choose(clampi(maxi(_chosen, 0) + step, 0, _cards.size() - 1))
	elif k in [KEY_ENTER, KEY_KP_ENTER]:
		_on_activated()
	elif k == KEY_ESCAPE:
		_menu_key(KEY_E)
	else:
		_menu_key(k)
		if not k in [KEY_P, KEY_L, KEY_N, KEY_O, KEY_S, KEY_E]:
			return
	get_viewport().set_input_as_handled()


## The menu line's words by their keys.
func _menu_key(key: int) -> void:
	if _opening:
		return
	match key:
		KEY_P, KEY_L, KEY_N:
			_on_activated()      # LOAD and NEW PARTY: the game's own start menu offers both
		KEY_O:
			_sort_index = (_sort_index + 1) % SORTS.size()
			sort_column = String(SORTS[_sort_index][1])
			sort_descending = bool(SORTS[_sort_index][2])
			refresh()
			if _chosen < 0:
				_select_first_playable()
		KEY_S:
			open_settings()
		KEY_E:
			get_tree().quit()


func _on_activated() -> void:
	if _opening or _chosen < 0 or _chosen >= _mine.size():
		return
	var r: Dictionary = _mine[_chosen]
	if r.status == GameLibrary.PLAYABLE:
		open_requested.emit(String(r.id), String(r.path))
	elif r.status == GameLibrary.WRONG_VERSION:
		_warn_version(r)
	else:
		_note.text = "%s: %s." % [String(r.title).capitalize(), String(r.status).to_lower()]


# --- Settings (step 3): the library folder and each supported game's own folder ------------------------------------

var _settings: AcceptDialog
var _fields := {}            # settings key ("launcher/folder", "game/path", "game/path_curse") -> LineEdit
var _browse: FileDialog
var _browse_for := ""


## The settings window: the library folder (searched two levels down for every game) and each supported game's own
## folder (it wins over the search). Saved to GBR's settings; the list is read again.
func open_settings() -> void:
	if _settings == null:
		_settings = AcceptDialog.new()
		_settings.title = "Settings"
		_settings.ok_button_text = "Save"
		_settings.add_cancel_button("Cancel")
		_settings.confirmed.connect(_save_settings)
		add_child(_settings)
		_browse = FileDialog.new()
		_browse.file_mode = FileDialog.FILE_MODE_OPEN_DIR
		_browse.access = FileDialog.ACCESS_FILESYSTEM
		_browse.dir_selected.connect(func(d: String) -> void:
			if _fields.has(_browse_for):
				(_fields[_browse_for] as LineEdit).text = d)
		_browse.file_selected.connect(func(f: String) -> void:
			if _fields.has(_browse_for):
				(_fields[_browse_for] as LineEdit).text = f)
		add_child(_browse)
	for c in _settings.get_children():
		if c is GridContainer:
			c.queue_free()
	_fields.clear()
	var config := ConfigFile.new()
	config.load(settings_path)
	var grid := GridContainer.new()
	grid.columns = 3
	_settings.add_child(grid)
	_field(grid, config, "launcher/folder", "Library folder (searched two levels down)")
	for g in GameLibrary.supported_games():
		var id := String(g.id)
		var key := "game/path" if id == GameData.DEFAULT_GAME else "game/path_" + id
		_field(grid, config, key, "%s folder" % String(g.get("title", id)).capitalize())
		_field(grid, config, "launcher/art_" + id, "%s picture (PNG or JPG)" % String(g.get("title", id)).capitalize(), true)
	_settings.popup_centered(Vector2i(900, 0))


func _field(grid: GridContainer, config: ConfigFile, key: String, label: String, file := false) -> void:
	var l := Label.new()
	l.text = label
	grid.add_child(l)
	var e := LineEdit.new()
	e.custom_minimum_size = Vector2(520, 0)
	var parts := key.split("/")
	e.text = str(config.get_value(parts[0], parts[1], ""))
	e.placeholder_text = "(none)"
	grid.add_child(e)
	_fields[key] = e
	var b := Button.new()
	b.text = "Browse"
	b.pressed.connect(func() -> void:
		_browse_for = key
		_browse.file_mode = FileDialog.FILE_MODE_OPEN_FILE if file else FileDialog.FILE_MODE_OPEN_DIR
		_browse.filters = PackedStringArray(["*.png, *.jpg, *.jpeg ; Pictures"]) if file else PackedStringArray()
		_browse.popup_centered_ratio(0.7))
	grid.add_child(b)


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	for key in _fields:
		var parts := String(key).split("/")
		var v := (_fields[key] as LineEdit).text.strip_edges()
		if v == "":
			if config.has_section_key(parts[0], parts[1]):
				config.erase_section_key(parts[0], parts[1])
		else:
			config.set_value(parts[0], parts[1], v)
	config.save(settings_path)
	_art_cache.clear()
	load_rows()


# --- Step 5: a copy we don't know -------------------------------------------------------------------------------

var _warning: ConfirmationDialog


## A wrong version opens only after a warning (Jeremy's answer 3 (a)).
func _warn_version(r: Dictionary) -> void:
	if _warning == null:
		_warning = ConfirmationDialog.new()
		_warning.title = "Wrong version"
		_warning.ok_button_text = "Open anyway"
		add_child(_warning)
	for c in _warning.confirmed.get_connections():
		_warning.confirmed.disconnect(c.callable)
	_warning.dialog_text = ("This copy of %s isn't one Gold Box Reforged knows\n(%s).\nIt may not play as the original. "
		+ "Open it anyway?") % [String(r.title).capitalize(), String(r.path)]
	_warning.confirmed.connect(func() -> void: open_requested.emit(String(r.id), String(r.path)))
	_warning.popup_centered()

