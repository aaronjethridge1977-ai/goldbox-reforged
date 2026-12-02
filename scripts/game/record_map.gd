class_name RecordMap
extends RefCounted
## Another game's character record moved into the engine's (Pool's 285-byte) record as a party loads (main chat 181):
## the engine reads Pool's offsets everywhere, so a game whose record differs gives a table of its fields in content
## (content/<game>/record.json: its record's size, its item file's extension, and each field's engine offset, game
## offset and length). Pool has no table: its records load as they are. Curse's: 422 bytes, items in .SWG.

const ENGINE_SIZE := 285

static var _loaded := false
static var _table := {}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var path := GameData.content_file("record.json")
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		_table = data


## True when the game's records need moving (a table in content).
static func active() -> bool:
	_load()
	return not _table.is_empty()


## The game's record size (Pool's 285 when there is no table).
static func game_size() -> int:
	_load()
	return int(_table.get("size", ENGINE_SIZE))


## The extension of the game's item file beside a record (Pool's ITM; Curse's SWG).
static func items_extension() -> String:
	_load()
	return String(_table.get("items", "ITM"))


## The extension of the game's effects file beside a record (Pool's SPC; Curse's FX, the same 9-byte records).
static func effects_extension() -> String:
	_load()
	return String(_table.get("effects", "SPC"))


## The table's fields: [what, the engine's offset, the game's offset, length] (offsets as hex strings); [] for Pool.
static func fields() -> Array:
	_load()
	return _table.get("fields", [])


## A record of the game as the engine keeps it: the table's fields copied to their engine offsets, the rest 0.
## Pool's (no table) comes back as it is.
static func to_engine(d: PackedByteArray) -> PackedByteArray:
	_load()
	if _table.is_empty():
		return d
	var out := PackedByteArray()
	out.resize(ENGINE_SIZE)
	for f in _table.get("fields", []):
		var e := String(f[1]).hex_to_int()
		var g := String(f[2]).hex_to_int()
		var n := int(f[3])
		for i in n:
			if g + i < d.size() and e + i < ENGINE_SIZE:
				out[e + i] = d[g + i]
	return out


## The engine's record moved back into the game's (main chat 182): the game's own record as it was loaded (raw: its
## fields ours doesn't model kept as they were; empty: zeros) with the table's fields written over it from the engine's
## offsets. Pool's (no table) comes back as it is.
static func from_engine(d: PackedByteArray, raw: PackedByteArray) -> PackedByteArray:
	_load()
	if _table.is_empty():
		return d
	var out := raw.duplicate()
	out.resize(game_size())
	for f in _table.get("fields", []):
		var e := String(f[1]).hex_to_int()
		var g := String(f[2]).hex_to_int()
		var n := int(f[3])
		for i in n:
			if e + i < d.size() and g + i < out.size():
				out[g + i] = d[e + i]
	return out
