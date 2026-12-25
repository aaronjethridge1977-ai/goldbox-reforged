class_name CompanionSave
extends RefCounted
## Our additions to one of the original's saved games, in a file of their own beside it
## (decided, Methods 3, 2026-11-14): SAVGAM<letter>.GBR in the game folder, next to
## SAVGAM<letter>.DAT. The original's files stay byte for byte the original's, so the save
## still loads in DOSBox.
##
## A ConfigFile:
##   [save] savgam_sha256  the SHA-256 of SAVGAM<letter>.DAT as it was written with this
##                         companion. One that doesn't match (the slot saved over by the
##                         original, or by a build without companions) is stale: ignored.
##   [qol]  visited        the automap's squares (Automap.to_save()).
##          label          the player's own name for the save (set_label; the save/load menu).
## Later additions (the quest tracker...) go in [qol] beside it.
## No companion, or a stale one: the game loads with an empty map, which maps from there.


static func path(game_path: String, letter: String) -> String:
	return GameData.save_folder(game_path).path_join("SAVGAM%s.GBR" % letter.to_upper())


static func _savgam(game_path: String, letter: String) -> String:
	return GameData.real_path(GameData.save_folder(game_path).path_join(GameData.save_file(letter)))


## Writes the companion for the save just written in that slot. `qol`: key -> value.
static func write(game_path: String, letter: String, qol: Dictionary) -> bool:
	var hash := FileAccess.get_sha256(_savgam(game_path, letter))
	if hash == "":
		return false
	var cfg := ConfigFile.new()
	cfg.set_value("save", "savgam_sha256", hash)
	for k in qol:
		cfg.set_value("qol", k, qol[k])
	_summaries.erase(path(game_path, letter))
	var ok := cfg.save(path(game_path, letter)) == OK
	_summaries.erase(path(game_path, letter))
	return ok


## The save list's view of a slot's companion (P255, main chat 304): {"state": "none" / "ok" / "stale", "label",
## "map"} as state() and read() give them, from one parse of the file kept while the file's modified time and size
## stay the same (write() forgets it). A companion is about 300 KB once the message log is full (2000 entries), and
## the list read every slot's twice on each open: Jeremy's rare hang opening the save menu on a busy PC.
static func summary(game_path: String, letter: String) -> Dictionary:
	var p := path(game_path, letter)
	if not FileAccess.file_exists(p):
		return {"state": "none", "label": "", "map": false}
	var f := FileAccess.open(p, FileAccess.READ)
	var stamp := "%d/%d" % [FileAccess.get_modified_time(p), f.get_length() if f != null else -1]
	f = null
	var c: Dictionary = _summaries.get(p, {})
	if String(c.get("stamp", "")) != stamp:
		c = {"stamp": stamp, "ok": false, "sha": "", "label": "", "map": false}
		var cfg := ConfigFile.new()
		if cfg.load(p) == OK:
			c.ok = true
			c.sha = String(cfg.get_value("save", "savgam_sha256", ""))
			c.label = String(cfg.get_value("qol", "label", ""))
			var visited = cfg.get_value("qol", "visited", {})
			c.map = visited is Dictionary and (visited as Dictionary).size() > 0
		_summaries[p] = c
	var fresh: bool = c.ok and c.sha == FileAccess.get_sha256(_savgam(game_path, letter))
	return {"state": "ok" if fresh else "stale", "label": c.label if fresh else "", "map": c.map if fresh else false}


static var _summaries := {}


## Sets (or with "" clears) the player's own name for the slot's save ([qol] label; Q10, chat 39),
## keeping the companion's other values. A missing or stale companion gives one holding the label
## alone (a stale one's map belongs to another save). False when the slot has no save.
static func set_label(game_path: String, letter: String, label: String) -> bool:
	if not FileAccess.file_exists(_savgam(game_path, letter)):
		return false
	var qol := read(game_path, letter, true)
	label = clean_label(label)
	if label == "":
		qol.erase("label")
	else:
		qol["label"] = label
	return write(game_path, letter, qol)


## A label as kept: spaces at the ends dropped, capitals (the original's font has no small
## letters), at most LABEL_MAX characters.
static func clean_label(label: String) -> String:
	return label.strip_edges().to_upper().left(LABEL_MAX).strip_edges()


const LABEL_MAX := 24


## "none" (no companion), "ok" (it belongs to the slot's save) or "stale" (another save's), quietly
## (the save list, SaveSlots).
static func state(game_path: String, letter: String) -> String:
	var p := path(game_path, letter)
	if not FileAccess.file_exists(p):
		return "none"
	var cfg := ConfigFile.new()
	if cfg.load(p) != OK:
		return "stale"
	var ok := String(cfg.get_value("save", "savgam_sha256", "")) == FileAccess.get_sha256(_savgam(game_path, letter))
	return "ok" if ok else "stale"


## The slot's [qol] values, or {} when there is no companion or it belongs to another save.
## `quiet`: no line about a stale companion (the save list reads every slot).
static func read(game_path: String, letter: String, quiet: bool = false) -> Dictionary:
	var p := path(game_path, letter)
	if not FileAccess.file_exists(p):
		return {}
	var cfg := ConfigFile.new()
	if cfg.load(p) != OK:
		return {}
	if String(cfg.get_value("save", "savgam_sha256", "")) != FileAccess.get_sha256(_savgam(game_path, letter)):
		if not quiet:
			print("   (the automap of saved game %s belongs to an older save: not loaded)" % letter.to_upper())
		return {}
	var out := {}
	if cfg.has_section("qol"):
		for k in cfg.get_section_keys("qol"):
			out[k] = cfg.get_value("qol", k)
	return out
