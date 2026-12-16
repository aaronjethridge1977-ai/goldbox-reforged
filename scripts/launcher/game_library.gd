class_name GameLibrary
extends RefCounted
## The launcher's list of games (docs/launcher.md, step 1; main chat 183): every supported game from its own
## content/<id>/game.json (title, series, year, folder, marker, marker_not), every other Gold Box title from
## content/library.json, and where each supported game's files were found. Reads only content, directory listings
## and settings: nothing game-specific loads here (the game is a setting chosen once per process: GameData).
##
## Where a game is looked for, first found wins:
##   1. its own folder in the settings ([game] path for Pool, path_<id> for another; as GameData);
##   2. the library folder ([launcher] folder), with its subfolders two levels down;
##   3. beside the project and beside the executable: the game's own folder ("Pool of Radiance/POOLRAD"), then the
##      folder itself searched two levels down.

const PLAYABLE := "Playable"
const NOT_FOUND := "Not found"
const FOUND_UNSUPPORTED := "Found, not yet supported"
const UNSUPPORTED := "Not yet supported"
const WRONG_VERSION := "Wrong version"

const SEARCH_DEPTH := 2


## One row a game: {id, title, series, year, status, path, last_played (unix seconds, 0 never), supported}.
static func entries(settings_path: String = GameData.SETTINGS_PATH) -> Array:
	var config := ConfigFile.new()
	config.load(settings_path)
	var out: Array = []
	for g in supported_games():
		var path := find_folder(g, config)
		var status := NOT_FOUND
		if path != "":
			# Step 5: a copy whose START.EXE and GAME.OVR aren't a known pair (game.json known_copies) is a wrong
			# version: listed and openable with a warning (Jeremy's answer 3 (a)).
			var known := GameCopy.known_copies(g)
			status = PLAYABLE if known.is_empty() or known.has(GameCopy.copy_key(path)) else WRONG_VERSION
		out.append({"id": g.id, "title": String(g.get("title", g.id)), "series": String(g.get("series", "")),
			"year": int(g.get("year", 0)), "status": status, "path": path,
			"last_played": int(config.get_value("launcher", "last_" + String(g.id), 0)), "supported": true,
			"test": String(g.get("test", {}).get("card", "")) if GameData.test_build() else ""})
	var lib = JSON.parse_string(FileAccess.get_file_as_string("res://content/library.json"))
	if lib is Dictionary:
		var listed := out.map(func(e: Dictionary) -> String: return String(e.id))
		for t in lib.get("titles", []):
			if String(GameData.GAME_ALIASES.get(String(t.id), String(t.id))) in listed:
				continue    # a test build lists a lab-only game as supported (main chat 263): not twice
			var found := ""
			if t.has("marker"):
				found = find_folder(t, config)
			out.append({"id": String(t.id), "title": String(t.title), "series": String(t.get("series", "")),
				"year": int(t.get("year", 0)), "status": FOUND_UNSUPPORTED if found != "" else UNSUPPORTED,
				"path": found, "last_played": 0, "supported": false})
	return out


## Every content/<id>/game.json, sorted by id ("curse", "poolrad").
static func supported_games() -> Array:
	var out: Array = []
	var dir := DirAccess.open("res://content")
	if dir == null:
		return out
	var ids := Array(dir.get_directories())
	ids.sort()
	for id in ids:
		var p := "res://content/%s/game.json" % id
		if not FileAccess.file_exists(p):
			continue
		var g = JSON.parse_string(FileAccess.get_file_as_string(p))
		# A game still being built (game.json lab_only: Silver Blades, main chat 252) stays off the list; the lab opens
		# it by GBR_GAME and content/library.json lists it as not yet supported. A test build lists it when its game.json
		# has a "test" entry (GameData.test_build; main chat 263).
		if g is Dictionary and (not bool(g.get("lab_only", false)) or (GameData.test_build() and g.has("test"))):
			g["id"] = String(g.get("id", id))
			out.append(g)
	return out


## Where game `g` (a game.json) is, "" when nowhere (the order above).
static func find_folder(g: Dictionary, config: ConfigFile) -> String:
	var id := String(g.get("id", ""))
	var own := str(config.get_value("game", "path" if id == GameData.DEFAULT_GAME else "path_" + id, ""))
	if own != "" and is_game_folder(g, own):
		return own
	var lib := str(config.get_value("launcher", "folder", ""))
	if lib != "":
		var hit := search(g, lib, SEARCH_DEPTH)
		if hit != "":
			return hit
	var sub := String(g.get("folder", ""))
	for base in [ProjectSettings.globalize_path("res://"), OS.get_executable_path().get_base_dir()]:
		if sub != "" and is_game_folder(g, String(base).path_join(sub)):
			return String(base).path_join(sub)
	for base in [ProjectSettings.globalize_path("res://"), OS.get_executable_path().get_base_dir()]:
		var hit := search(g, String(base), SEARCH_DEPTH)
		if hit != "":
			return hit
	return ""


## `folder` or a subfolder down to `depth` levels holding the game's marker and not its marker_not; "" if none.
## Subfolders are tried in name order.
static func search(g: Dictionary, folder: String, depth: int) -> String:
	if folder == "" or not DirAccess.dir_exists_absolute(folder):
		return ""
	if is_game_folder(g, folder):
		return folder
	if depth <= 0:
		return ""
	var dir := DirAccess.open(folder)
	if dir == null:
		return ""
	var subs := Array(dir.get_directories())
	subs.sort()
	for s in subs:
		if String(s).begins_with("."):
			continue
		var hit := search(g, folder.path_join(s), depth - 1)
		if hit != "":
			return hit
	return ""


## The folder holds the game's marker file (any case) and not its marker_not.
static func is_game_folder(g: Dictionary, folder: String) -> bool:
	var marker := String(g.get("marker", ""))
	if marker == "" or folder == "" or not GameData.exists(folder.path_join(marker)):
		return false
	var marker_not := String(g.get("marker_not", ""))
	return marker_not == "" or not GameData.exists(folder.path_join(marker_not))


## Rows sorted by `column` (title, series, year, status, last_played), the not-found and unsupported ones after the
## others for the status column, ties by title.
static func sorted_rows(rows: Array, column: String, descending: bool) -> Array:
	var out := rows.duplicate()
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x = a.get(column)
		var y = b.get(column)
		if column == "status":
			x = _status_rank(String(x))
			y = _status_rank(String(y))
		if x == y:
			return String(a.title) < String(b.title)
		return (x > y) if descending else (x < y))
	return out


static func _status_rank(s: String) -> int:
	return [PLAYABLE, WRONG_VERSION, FOUND_UNSUPPORTED, NOT_FOUND, UNSUPPORTED].find(s)


## Rows whose title or series holds `text` (any case); all when it is empty.
static func filtered(rows: Array, text: String) -> Array:
	var t := text.strip_edges().to_lower()
	if t == "":
		return rows
	return rows.filter(func(r: Dictionary) -> bool:
		return String(r.title).to_lower().contains(t) or String(r.series).to_lower().contains(t))


## The game's title picture from its own files (game.json "title_art": TITLE.DAX's block, and a block drawn over it
## at x, y as the game's title screen does: Curse's logo, block 3 at 48,88, seen in DOSBox pixel for pixel, main
## chat 183); null when the folder or the file isn't there. Nothing is shipped.
static func title_art(g: Dictionary, folder: String) -> Image:
	var art: Dictionary = g.get("title_art", {})
	if art.is_empty() or folder == "":
		return null
	var dax := DaxFile.open(folder.path_join("TITLE.DAX"))
	var base := _block(dax, int(art.get("block", 2)))
	if base == null:
		return null
	var over: Array = art.get("over", [])
	if over.size() == 3:
		var top := _block(dax, int(over[0]))
		if top != null:
			base = base.duplicate()
			base.blit_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i(int(over[1]), int(over[2])))
	return base


static func _block(dax: DaxFile, id: int) -> Image:
	if dax == null or not dax.blocks.has(id):
		return null
	var pic := EgaPicture.decode(dax.blocks[id])
	return pic.frames[0] if pic != null and not pic.frames.is_empty() else null


## The player's own picture for game `id` ([launcher] art_<id>, a PNG or JPG file), else the game's title art.
static func art_for(row: Dictionary, settings_path: String = GameData.SETTINGS_PATH) -> Image:
	var config := ConfigFile.new()
	config.load(settings_path)
	var own := str(config.get_value("launcher", "art_" + String(row.id), ""))
	if own != "" and FileAccess.file_exists(own):
		var im := Image.load_from_file(own)
		if im != null and not im.is_empty():
			return im
	for g in supported_games():
		if String(g.id) == String(row.id):
			return title_art(g, String(row.path))
	return null

