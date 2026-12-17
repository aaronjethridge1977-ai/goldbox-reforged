class_name CurseImport
extends RefCounted
## A Curse of the Azure Bonds character (.GUY, 422 bytes) brought into Secret of the Silver Blades as that game's ADD,
## CURSE does it (main chat 254): content/<game>/curse_import.json says how (the table, the rules kept and dropped;
## checked on DOSBox's import of party A's six files). The result is the game's own record (439 bytes), loaded as a
## save's is (RecordMap) and kept as the member's game record, so a save writes it back with the engine's fields over it.

static var _table := {}
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var path := GameData.content_file("curse_import.json")
	if FileAccess.file_exists(path):
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			_table = data


## True when the game imports Curse's characters (a table in content).
static func active() -> bool:
	_load()
	return not _table.is_empty()


static func _hex(v) -> int:
	return String(v).hex_to_int()


## Curse's record `guy` as the game's record; `place` the member's place in the party at joining (0 first). Empty when
## the game has no such import or the record is short.
static func convert_record(guy: PackedByteArray, place: int) -> PackedByteArray:
	_load()
	if _table.is_empty() or guy.size() < int(_table.get("from_size", 422)):
		return PackedByteArray()
	var out := PackedByteArray()
	out.resize(RecordMap.game_size())
	# The name, its spaces cut at both ends (a Pascal string: the length, then the letters).
	var name := ""
	for i in mini(guy[0], int(_table.get("name_length", 16)) - 1):
		name += char(guy[1 + i])
	name = name.strip_edges()
	out[0] = name.length()
	for i in name.length():
		out[1 + i] = name.unicode_at(i) & 255
	for f in _table.get("copy", []):
		var from := _hex(f[1])
		var to := _hex(f[2])
		for i in int(f[3]):
			if to + i < out.size() and from + i < guy.size():
				out[to + i] = guy[from + i]
	# The known spells, but those the game has given other meanings (cleared).
	var ks: Dictionary = _table.get("known_spells", {})
	if not ks.is_empty():
		var cleared := {}
		for n in ks.get("cleared", []):
			cleared[int(n)] = true
		for k in range(1, int(ks.get("count", 100)) + 1):
			if not cleared.has(k):
				out[_hex(ks.to) + k - 1] = guy[_hex(ks.from) + k - 1]
	# The race renumbered.
	var rc: Dictionary = _table.get("race", {})
	if not rc.is_empty():
		out[_hex(rc.to)] = int(rc.get("map", {}).get(str(guy[_hex(rc.from)]), 7))
	# The permanent Strength cut to the race's and sex's highest.
	var smax: Dictionary = _table.get("strength_max", {})
	if not smax.is_empty() and rc.has("to"):
		var lim = smax.get(str(out[_hex(rc.to)]), null)
		if lim is Array:
			var s_at := _hex(_table.get("strength_at", "0x10"))
			_repair_slipped(out, s_at)
			var top := int(lim[out[_hex(_table.get("gender_at", "0x11F"))] & 1])
			if out[s_at] > top:
				out[s_at] = top
	if _table.has("place_at"):
		out[_hex(_table.place_at)] = place & 255
	if is_paladin(out):
		out[_hex(_table.get("cure_disease_at", "0x6D"))] = 1
	return out


## P216 in the import (Combat 175's request; docs/original-bugs.md C2): a Curse record the Pool import slipped (the
## permanent Strength byte at `s_at` holds the race's percentile cap, 100 or 50, above any score) would be cut to the
## race's top, so a female 16 came over as 18. With ORIGINAL'S BUGS off (as Curse's ItemPowers.repair_slipped_strength)
## the score is put back first: 18 when the record holds a percentage (only an 18 has one), else the current byte when 18
## or less; a current byte above 25 too (a slip already hit) takes the same score (the import drops items and effects).
## A slipped record with no percentage and its current byte above 18 is left to the cut. Switch on: as the original.
static func _repair_slipped(out: PackedByteArray, s_at: int) -> void:
	if OriginalBugs.on() or out.size() <= s_at + 13 or out[s_at] <= 25:
		return
	var real := 18 if out[s_at + 13] > 0 else (int(out[s_at + 1]) if out[s_at + 1] <= 18 else -1)
	if real < 3:
		return
	out[s_at] = real
	if out[s_at + 1] > 25:
		out[s_at + 1] = real


## True when the class `cls` counts for the record `rec` (the game's): a level in it, or a human's earlier class once
## the current class has passed the level it changed at.
static func has_class(rec: PackedByteArray, cls: int) -> bool:
	_load()
	var lv := _hex(_table.get("class_levels_at", "0x111"))
	if rec[lv + cls] > 0:
		return true
	if rec[_hex(_table.get("former_class_at", "0x101"))] != cls or rec[_hex(_table.race.to)] != int(_table.race.get("human", 6)):
		return false
	var cur := 0
	for i in 6:      # the first class with a level, the thief's not counted (a human's current class)
		if rec[lv + i] > 0:
			cur = rec[lv + i]
			break
	return cur > rec[_hex(_table.get("level_at_change_at", "0xEF"))]


static func is_paladin(rec: PackedByteArray) -> bool:
	return has_class(rec, int(_table.get("paladin", 3)))


## The effects the import gives (a ranger's, a paladin's), as effect file records: no time limit, power 255.
static func class_effects(rec: PackedByteArray) -> PackedByteArray:
	_load()
	var out := PackedByteArray()
	var by_class: Dictionary = _table.get("class_effects", {})
	for c in by_class:
		if has_class(rec, int(c)):
			for e in by_class[c]:
				var r := PackedByteArray([int(e), 0, 0, 255, 0, 0, 0, 0, 0])
				out.append_array(r)
	return out


## A Curse character file as a member of the game, its game record kept (PartyMember.GAME_RECORD_META); null when it
## can't be read. No items (Curse's .SWG is not read) and no racial effects; the class effects, then any effects file
## of the game's kind beside it under the file's own name.
static func member(guy_path: String, place: int, game_path: String = "") -> PartyMember:
	var guy := GameData.read_bytes(guy_path)
	var rec := convert_record(guy, place)
	if rec.is_empty():
		return null
	var d := RecordMap.to_engine(rec)
	var m := PartyMember.from_bytes(d, PackedByteArray())
	if m == null:
		return null
	m.set_meta(PartyMember.GAME_RECORD_META, rec)
	m.npc = d[0x84]
	# The import works the record's THAC0 and AC out again (DOSBox, main chat 254: ALWYN's 0x2F / 0x3C saved as 0x2C /
	# 0x32 after ADD, CURSE): not a loaded save's kept cache (PartyMember._keep_record_cache).
	m._cache_from_record = false
	m.affects = []
	SpecialAffects.add_records(m, class_effects(rec))
	var fx := String(_table.get("effects_file", ""))
	if fx != "":
		SpecialAffects.add_records(m, GameData.read_bytes(guy_path.get_basename() + "." + fx))
	m.raise_highest()
	m.refresh_load_word()
	# ... and the load ends with the game's class rules (Talonius' Silver Blades saveload.pas LoadChar: RecalcStats, then
	# RecalcClassStats; read only; main chat 255: DURGIN's saves and thief skills, ALWYN's and NESSA's slots).
	if game_path == "":
		game_path = ClassTables.shared_path()     # the party menu's ADD passes none: the game the tables came from
	if game_path != "" and SilverRules.active():
		SilverRules.recalc(m, ClassTables.shared(game_path))
	return m
