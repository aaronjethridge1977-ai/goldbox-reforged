class_name GameData
extends RefCounted
## Which game is loaded, and the player's own DOS data folder for it.
##
## The game (main chat 181, Jeremy 2026-12-01 17:51: Curse loads in our engine): Pool of Radiance
## ("poolrad") unless one of these names another, first found wins:
##   1. Command line:  --game=curse  (after `--` when run from the editor)
##   2. Environment:   GBR_GAME=curse (as the lab's tools; "pool" is Pool too)
##   3. Settings file: user://settings.cfg, key [game] id
## Each game's description is content: res://content/<id>/game.json (its title, its folder, the file
## that marks it, the offsets of the tables read from its START.EXE). Its other content files
## (areas, quests, wall marks) sit beside it: content_file().
##
## The folder's search order:
##   1. Command line:  --game-path="D:/path/to/POOLRAD"  (after `--` when run from the editor)
##   2. Settings file: user://settings.cfg, key [game] path (Pool), path_<id> (another game)
##   3. Default:       "<project folder>/<the game's folder>" (Pool: "Pool of Radiance/POOLRAD", the GOG
##                     install copied beside the project), or the same path beside the executable in exported builds

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_GAME := "poolrad"
## The names the game setting takes for each game (the lab's GBR_GAME says "pool").
## Silver Blades (main chat 252): lab only so far (content/silverblades/game.json lab_only); Champions of Krynn (main chat
## 269) too (content/champions; "krynn1" is content/library.json's row for it); Death Knights of Krynn (Combat Chat 210)
## too (content/deathknights; "krynn2"); Pools of Darkness (main chat 300: the pack and its record map only, no engine work).
const GAME_ALIASES := {"pool": "poolrad", "poolrad": "poolrad", "curse": "curse", "coab": "curse",
	"silverblades": "silverblades", "silver": "silverblades", "sotsb": "silverblades",
	"champions": "champions", "krynn": "champions", "krynn1": "champions", "cok": "champions",
	"deathknights": "deathknights", "dkk": "deathknights", "krynn2": "deathknights",
	"pools": "pools", "pod": "pools", "darkness": "pools"}

static var _game_id := ""
static var _game := {}
## The launcher's choice (main chat 183, docs/launcher.md step 2): the game and the folder it was found in, set once
## before anything game-specific loads; from_library: the game was opened from the library (its start menu offers
## the way back).
static var chosen_path := ""
static var from_library := false


## The library opens game `id` found in `path` (before the game's scene loads; nothing of a game is cached yet).
static func choose(id: String, path: String) -> void:
	_game_id = String(GAME_ALIASES.get(id, id))
	_game = {}
	chosen_path = path
	from_library = true


## The loaded game's id ("poolrad", "curse"): the content folder's name.
static func game_id() -> String:
	if _game_id == "":
		_game_id = _pick_game()
	return _game_id


## The loaded game's description (content/<id>/game.json), {} when it has none.
static func game() -> Dictionary:
	if _game.is_empty():
		var data = JSON.parse_string(FileAccess.get_file_as_string(content_file("game.json")))
		_game = data if data is Dictionary else {}
	return _game


## A test build (docs/silver-blades-changes.md section 18 item 4; the Lead's go, 2026-12-16 11:01): an export with the
## feature tag "test_build" (its own preset), or the lab's GBR_TEST_BUILD=1. It lists a lab-only game that has a
## "test" entry in its game.json (Silver Blades, to the Mines' levels) and stops it where the stretch ends.
## Also a debug run with no GBR_GAME (Jeremy's, from the project after a pull: the Lead, 2026-12-16 18:25, Jeremy's
## ruling); the lab's runs name their game, and a release export is never a debug build.
static func test_build() -> bool:
	return OS.has_feature("test_build") or OS.get_environment("GBR_TEST_BUILD") == "1" \
			or (OS.is_debug_build() and OS.get_environment("GBR_GAME") == "")


## In a test build, whether a NEW_ECL to `block` leaves the game's tested stretch (game.json "test" -> "blocks": the
## script blocks it may enter; Silver Blades' block ids are unique across its ECL files, and a NEW_ECL's set cell
## needn't name the file the block is in: the teleporter writes set 2 for the Well, block 33 in ECL1); never outside a
## test build or for a game without the list.
static func test_stops(block: int) -> bool:
	if not test_build():
		return false
	var blocks: Array = game().get("test", {}).get("blocks", [])
	return not blocks.is_empty() and not blocks.has(float(block)) and not blocks.has(block)


## A content file of the loaded game: res://content/<id>/<file>.
static func content_file(file: String) -> String:
	return "res://content/%s/%s" % [game_id(), file]


## A table's offset in START.EXE's data segment, from the game's description ("start_exe" -> group -> name,
## written "0x0F03"); -1 when the game has none (its rules aren't read yet).
## A wording the game prints in its own way (game.json "words": {key: text}), else Pool's `default` (main chat 185:
## Curse's spell-list titles).
static func word(key: String, default: String) -> String:
	return String(game().get("words", {}).get(key, default))


static func ds_offset(group: String, name: String) -> int:
	var g = game().get("start_exe", {}).get(group, {})
	if not g is Dictionary or not g.has(name):
		return -1
	return String(g[name]).hex_to_int()


## An offset in the game's saved-game file (content/<game>/game.json "save" -> name, hex), `default` when the
## game's description gives none (Pool's offsets are the defaults at each use).
static func save_offset(name: String, default: int) -> int:
	var g = game().get("save", {})
	if not g is Dictionary or not g.has(name):
		return default
	return String(g[name]).hex_to_int()


## The original's saved-game file for slot `letter` (SAVGAM<letter>.DAT; Death Knights' .PTY: game.json "save" ext,
## Combat Chat 210).
static func save_file(letter: String) -> String:
	return "SAVGAM%s.%s" % [letter.to_upper(), String(game().get("save", {}).get("ext", "DAT"))]


static func _pick_game() -> String:
	var want := ""
	for arg in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if arg.begins_with("--game="):
			want = arg.trim_prefix("--game=")
			break
	if want == "":
		want = OS.get_environment("GBR_GAME")
	if want == "":
		var config := ConfigFile.new()
		if config.load(SETTINGS_PATH) == OK:
			want = str(config.get_value("game", "id", ""))
	return String(GAME_ALIASES.get(want.to_lower(), DEFAULT_GAME))


## The game's folder beside the project ("Pool of Radiance/POOLRAD").
static func default_subpath() -> String:
	return String(game().get("folder", "Pool of Radiance/POOLRAD"))


## A file every DOS copy of the game has; used to confirm the folder is right (Pool: GEO1.DAX).
static func marker_file() -> String:
	return String(game().get("marker", "GEO1.DAX"))


## The settings key holding the game's folder: Pool's stays "path".
static func _path_key() -> String:
	return "path" if game_id() == DEFAULT_GAME else "path_" + game_id()


static func find_game_path() -> String:
	for candidate in _candidates():
		if is_valid_game_path(candidate):
			return candidate
	return ""


static func is_valid_game_path(path: String) -> bool:
	if path == "" or not exists(path.path_join(marker_file())):
		return false
	return not has_marker_not(game(), path)


## The folder holds a file game `g` hasn't and a sibling game has (game.json "marker_not": one name or a list; Curse:
## GEO1.DAX, Pool's, so a Pool folder isn't taken for Curse; Silver Blades: GEO4.DAX, Curse's, and KRYNN.CFG and DKK.CFG,
## main chat 269: Champions' and Death Knights' folders also hold SOUND.DAX and no GEO4.DAX, and a library search met
## "Champions of Krynn" before "Secret of the Silver Blades").
static func has_marker_not(g: Dictionary, path: String) -> bool:
	var m = g.get("marker_not", "")
	for name in (m if m is Array else [m]):
		if String(name) != "" and exists(path.path_join(String(name))):
			return true
	return false


## The game's files are looked up without regard to case (Lead, 2026-11-19, chat 67): a Linux
## player's copy may hold lower-case names (taken from disks, some installers), and Linux file
## systems tell GEO1.DAX from geo1.dax. `path` as written when that file is there; otherwise the
## file in the same folder whose name differs only in case; otherwise `path` unchanged (so a new
## file is made with the name ours gives it, and a missing one stays missing). On Windows and Mac
## the first test answers. Saving over a save keeps the name the file already has.
static func real_path(path: String) -> String:
	if path == "" or FileAccess.file_exists(path):
		return path
	var dir_path := path.get_base_dir()
	var want := path.get_file().to_upper()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return path
	for f in dir.get_files():
		if f.to_upper() == want:
			return dir_path.path_join(f)
	return path


## The folder the game's saved games and character files are in (main chat 204, P165): the save path in the game's
## own setup file (game.json "cfg": the file and its line; Curse's CURSE.CFG line 3, Pool's POOL.CFG line 4: Talonius'
## gameboot, read only), a DOS path such as C:\SAVE\ found under the game's folder or a folder above it (DOSBox's C:
## is GOG's Curse folder, so C:\SAVE\ is <game>/SAVE; for Pool it is the folder above POOLRAD, so C:\POOLRAD\ is the
## game's own). The game's folder when there is no such file or the folder isn't there (the lab's copies have none).
## `g`: another game's game.json (P166: Curse's ADD > POOL reads Pool's own save folder); the open game's by default.
static func save_folder(game_path: String, g: Dictionary = {}) -> String:
	var cfg: Dictionary = (g if not g.is_empty() else game()).get("cfg", {})
	if game_path == "" or cfg.is_empty():
		return game_path
	var file := real_path(game_path.path_join(String(cfg.get("file", ""))))
	if not FileAccess.file_exists(file):
		return game_path
	var lines := FileAccess.get_file_as_string(file).split("\n")
	var n := int(cfg.get("save_line", 0)) - 1
	if n < 0 or n >= lines.size():
		return game_path
	var dos := lines[n].strip_edges().replace("\\", "/")
	if dos.length() < 2 or dos[1] != ":":
		return game_path
	var parts := dos.substr(2).split("/", false)
	var base := game_path
	for up in 3:
		var dir := _real_dir(base, parts)
		if dir != "":
			return dir
		var above := base.get_base_dir()
		if above == base or above == "":
			break
		base = above
	return game_path


## `base` followed by the folder names `parts`, each matched without regard to case; "" when one isn't there.
static func _real_dir(base: String, parts: PackedStringArray) -> String:
	var path := base
	for name in parts:
		var d := DirAccess.open(path)
		if d == null:
			return ""
		var found := ""
		for f in d.get_directories():
			if f.to_upper() == name.to_upper():
				found = f
				break
		if found == "":
			return ""
		path = path.path_join(found)
	return path


## FileAccess.file_exists, blind to the name's case (real_path).
static func exists(path: String) -> bool:
	return FileAccess.file_exists(real_path(path))


## FileAccess.get_file_as_bytes, blind to the name's case (real_path).
static func read_bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(real_path(path))


## Lists the data files in the game folder, sorted by name, in upper case (the names the engine
## asks for; real_path finds a file whose name is in lower case).
static func list_files(path: String, extension: String = "") -> PackedStringArray:
	var result := PackedStringArray()
	var dir := DirAccess.open(path)
	if dir == null:
		return result
	for file_name in dir.get_files():
		if extension == "" or file_name.get_extension().to_upper() == extension.to_upper():
			result.append(file_name.to_upper())
	result.sort()
	return result


## Per-game settings (main chat 184, docs/launcher.md step 3): ORIGINAL'S BUGS and the QoL switches are kept per game,
## the start menu's SETTINGS showing and changing the open game's. Pool's stay in [qol] as before (the old keys are
## Pool's); another game's in [qol_<id>], and a switch it has never set reads Pool's (so a new game starts with the
## player's choices, and the lab's and the checks' settings files, which write [qol], serve every game). The display,
## the mouse, the sound, RECORD MY GAME and the save list's look are the player's, not a game's: kept in [qol] for all.
const GLOBAL_SETTINGS := ["fullscreen", "fullscreen_scale", "mouse", "sound", "volume", "record_game", "savelist"]


## The settings file's section that keeps switch `key` for the open game.
static func settings_section(key: String) -> String:
	if key in GLOBAL_SETTINGS or game_id() == DEFAULT_GAME:
		return "qol"
	return "qol_" + game_id()


## Switch `key` for the open game from settings file `cf` (loaded), `default` when neither its section nor Pool's has it.
static func setting(cf: ConfigFile, key: String, default: Variant) -> Variant:
	var section := settings_section(key)
	if cf.has_section_key(section, key):
		return cf.get_value(section, key)
	return cf.get_value("qol", key, default)


## Sets switch `key` for the open game in settings file `cf` (the caller saves it).
static func set_setting(cf: ConfigFile, key: String, value: Variant) -> void:
	cf.set_value(settings_section(key), key, value)


## Every switch as the open game reads it (Pool's [qol] with the game's own on top): what a recording carries.
static func settings_snapshot(cf: ConfigFile) -> Dictionary:
	var out := {}
	for section in ["qol", settings_section("")]:
		if cf.has_section(section):
			for k in cf.get_section_keys(section):
				out[k] = cf.get_value(section, k)
	return out


static func save_game_path(path: String) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("game", _path_key(), path)
	config.save(SETTINGS_PATH)


static func _candidates() -> PackedStringArray:
	var result := PackedStringArray()
	if chosen_path != "":
		result.append(chosen_path)
	for arg in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if arg.begins_with("--game-path="):
			result.append(arg.trim_prefix("--game-path=").trim_prefix("\"").trim_suffix("\""))
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		result.append(str(config.get_value("game", _path_key(), "")))
	result.append(ProjectSettings.globalize_path("res://").path_join(default_subpath()))
	# Exported builds: look beside the executable.
	result.append(OS.get_executable_path().get_base_dir().path_join(default_subpath()))
	return result
