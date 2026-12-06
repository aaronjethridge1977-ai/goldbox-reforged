class_name Launcher
extends Control
## The game library, GBR's first screen (docs/launcher.md, Jeremy's decision 2026-12-02 11:10; his answers 11:50:
## going back restarts the program, the library shows even with one game found, a wrong version opens with a warning).
## Step 1 (main chat 183): the list (GameLibrary.entries: every supported game and the other Gold Box titles), its
## columns Title, Series, Year, Status, Last played; a click on a column's header sorts by it (again: the other way);
## the filter box keeps the rows whose title or series holds its text; the arrows choose, Enter or a double click opens
## a playable game (open_requested; the opening itself is step 2). Not-found and unsupported rows are dimmed.

signal open_requested(id: String, path: String)

const COLUMNS := ["title", "series", "year", "status", "last_played"]
const HEADERS := ["Title", "Series", "Year", "Status", "Last played"]
const DIM := Color(0.5, 0.5, 0.5)

var rows: Array = []
var sort_column := "title"
var sort_descending := false
var settings_path := GameData.SETTINGS_PATH

var _tree: Tree
var _art: TextureRect
var _art_cache := {}         # id -> Image (null: none)
var _filter: LineEdit
var _note: Label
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
	if _note != null:
		_note.text = "OPENING %s..." % String(GameData.game().get("title", id)).to_upper()
	if is_inside_tree():
		mouse_filter = Control.MOUSE_FILTER_STOP
		if _tree != null:
			_tree.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_tree.release_focus()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/main.tscn")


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
	bg.color = Color(0.05, 0.05, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 24
	box.offset_top = 16
	box.offset_right = -24
	box.offset_bottom = -16
	add_child(box)
	var title := Label.new()
	title.text = "GOLD BOX REFORGED"
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	var bar := HBoxContainer.new()
	box.add_child(bar)
	_filter = LineEdit.new()
	_filter.placeholder_text = "Filter: title or series"
	_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filter.text_changed.connect(func(_t: String) -> void: refresh())
	bar.add_child(_filter)
	var settings := Button.new()
	settings.text = "Settings"
	settings.pressed.connect(open_settings)
	bar.add_child(settings)
	_tree = Tree.new()
	_tree.columns = COLUMNS.size()
	_tree.column_titles_visible = true
	_tree.hide_root = true
	_tree.select_mode = Tree.SELECT_ROW
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in HEADERS.size():
		_tree.set_column_title(i, HEADERS[i])
		_tree.set_column_expand(i, i < 2)
		_tree.set_column_custom_minimum_width(i, [260, 140, 56, 170, 150][i])
	_tree.column_title_clicked.connect(_on_header)
	_tree.item_activated.connect(_on_activated)
	_tree.item_selected.connect(_show_art)
	_tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(middle)
	middle.add_child(_tree)
	# Step 4: the chosen game's picture (its own title art, or the player's picture), 320x200 drawn at 1.25x.
	_art = TextureRect.new()
	_art.custom_minimum_size = Vector2(400, 250)
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	middle.add_child(_art)
	_note = Label.new()
	_note.text = "Enter or a double click opens a playable game. Click a column's title to sort by it."
	box.add_child(_note)
	load_rows()


## Reads the list again (content, the folders, the settings).
func load_rows() -> void:
	rows = GameLibrary.entries(settings_path)
	refresh()
	_select_first_playable()


## The rows shown: filtered, sorted.
func shown_rows() -> Array:
	return GameLibrary.sorted_rows(GameLibrary.filtered(rows, _filter.text if _filter != null else ""), sort_column,
		sort_descending)


func refresh() -> void:
	if _tree == null:
		return
	var chosen := _chosen_id()
	_tree.clear()
	var root := _tree.create_item()
	for r in shown_rows():
		var it := _tree.create_item(root)
		it.set_metadata(0, r)
		var cells := [String(r.title), String(r.series), str(r.year) if int(r.year) > 0 else "", String(r.status),
			_when(int(r.last_played))]
		for i in cells.size():
			it.set_text(i, cells[i])
			if r.status != GameLibrary.PLAYABLE and r.status != GameLibrary.WRONG_VERSION:
				it.set_custom_color(i, DIM)
		if r.path != "":
			it.set_tooltip_text(0, String(r.path))
		if String(r.id) == chosen:
			it.select(0)
	for i in HEADERS.size():
		var mark := ""
		if COLUMNS[i] == sort_column:
			mark = " v" if sort_descending else " ^"
		_tree.set_column_title(i, HEADERS[i] + mark)


static func _when(t: int) -> String:
	if t <= 0:
		return ""
	var local := t + int(Time.get_time_zone_from_system().get("bias", 0)) * 60     # the player's own clock
	return Time.get_datetime_string_from_unix_time(local, true).substr(0, 16)


func _show_art() -> void:
	var it := _tree.get_selected()
	if it == null or _art == null:
		return
	var r: Dictionary = it.get_metadata(0)
	if not _art_cache.has(r.id):
		_art_cache[r.id] = GameLibrary.art_for(r, settings_path)
	var im = _art_cache[r.id]
	_art.texture = ImageTexture.create_from_image(im) if im != null else null


func _chosen_id() -> String:
	var it := _tree.get_selected() if _tree != null else null
	return String(it.get_metadata(0).id) if it != null else ""


func _select_first_playable() -> void:
	var root := _tree.get_root()
	if root == null:
		return
	var first := root.get_first_child()
	var it := first
	while it != null:
		if String(it.get_metadata(0).status) in [GameLibrary.PLAYABLE, GameLibrary.WRONG_VERSION]:
			it.select(0)
			_show_art()
			_tree.scroll_to_item(it)
			_tree.grab_focus()
			return
		it = it.get_next()
	if first != null:
		first.select(0)
	_tree.grab_focus()


func _on_header(column: int, _button: int) -> void:
	var c: String = COLUMNS[column]
	if c == sort_column:
		sort_descending = not sort_descending
	else:
		sort_column = c
		sort_descending = c == "last_played"     # the latest played first
	refresh()


func _on_activated() -> void:
	if _opening:
		return
	var it := _tree.get_selected()
	if it == null:
		return
	var r: Dictionary = it.get_metadata(0)
	if r.status == GameLibrary.PLAYABLE:
		open_requested.emit(String(r.id), String(r.path))
	elif r.status == GameLibrary.WRONG_VERSION:
		_warn_version(r)
	else:
		_note.text = "%s: %s." % [String(r.title), String(r.status).to_lower()]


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

