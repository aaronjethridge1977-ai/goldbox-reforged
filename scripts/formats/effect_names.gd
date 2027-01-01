class_name EffectNames
extends RefCounted
## The camp DISPLAY's effect labels a game keeps in its program, one per effect id (Silver Blades: fixed-size
## Pascal strings in START.EXE's data, an empty one for an effect DISPLAY leaves out). Read from the player's own game
## files, as the spell and item names are. game.json "display_effects": {"exe", "anchor" (a label whose id is known),
## "anchor_id", "size" (bytes per entry), "count"}; without it the game has no such table.
##
## Main chat 359: Silver's DISPLAY (DOSBox olab c359/st310/ds359 k03, dt359 k03-k10, the Player's
## H_p138f_wyverns_won): GARRET's effects 61 and 74 read FIRE RESISTANT (RING) and WEARING MAGICAL BOOTS, TOMAS' 56
## INVISIBLE (RING), KELVAN's 105 nothing (<NO MAGICAL EFFECTS>); the labels sit 38 bytes apart in the unpacked
## START.EXE, effect 1's "Blessed".

static var _names: Array = []
static var _path := ""
static var _game := ""


static func configured() -> bool:
	return not GameData.game().get("display_effects", {}).is_empty()


## The label for `effect`, upper-cased as the game's font draws it; "" when the table names none (or has no table).
static func label(effect: int) -> String:
	var cfg: Dictionary = GameData.game().get("display_effects", {})
	if cfg.is_empty():
		return ""
	var path := GameData.find_game_path()
	if _path != path or _game != GameData.game_id():
		_load(path, cfg)
	return String(_names[effect]).to_upper() if effect >= 0 and effect < _names.size() else ""


static func _load(path: String, cfg: Dictionary) -> void:
	_names = []
	_path = path
	_game = GameData.game_id()
	var image := Exepack.unpack(GameData.read_bytes(path.path_join(String(cfg.get("exe", "START.EXE")))))
	var anchor := String(cfg.get("anchor", ""))
	if image.is_empty() or anchor == "":
		return
	var needle := PackedByteArray([anchor.length()])
	needle.append_array(anchor.to_ascii_buffer())
	var at := ItemNames._find(image, needle)
	var size := int(cfg.get("size", 38))
	var base := at - int(cfg.get("anchor_id", 1)) * size
	if at < 0 or base < 0:
		return
	for i in int(cfg.get("count", 0)):
		var p := base + i * size
		if p + size > image.size():
			break
		var n := mini(image[p], size - 1)
		_names.append(image.slice(p + 1, p + 1 + n).get_string_from_ascii())
