class_name PoolImport
extends RefCounted
## A Pool of Radiance character brought into another Gold Box game as that game's own import does it (main chat 182):
## the game's content/<game>/import.json says how (Curse: its ConvertPoolRecord, checked on Player 89's DOSBox import).
## The result is the game's own record (Curse's 422 bytes), loaded as a save's is (RecordMap) and kept as the member's
## game record, so a save writes it back with the engine's fields over it.

static var _table := {}
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var path := GameData.content_file("import.json")
	if FileAccess.file_exists(path):
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			_table = data


## True when the game imports Pool's characters (a table in content).
static func active() -> bool:
	_load()
	return not _table.is_empty()


static func _hex(v) -> int:
	return String(v).hex_to_int()


## Pool's 285-byte record `pool` as the game's record; `place` the member's place in the party at joining (0 first).
## Empty when the game has no import or the record is short. `spc`: Pool's effects file beside it (<NAME>.SPC), for
## the member's own Strength under a raised one (own_strength).
static func convert_record(pool: PackedByteArray, place: int, game_path: String,
		spc := PackedByteArray()) -> PackedByteArray:
	_load()
	if _table.is_empty() or pool.size() < int(_table.get("from_size", 285)):
		return PackedByteArray()
	var out := PackedByteArray()
	out.resize(RecordMap.game_size())
	# Every field the game's record table moves, back from Pool's offset to the game's, but those the import skips.
	var skip: Array = _table.get("skip", [])
	var fields: Array = RecordMap.fields()
	for f in fields:
		if String(f[0]) in skip:
			continue
		_copy(out, _hex(f[2]), pool, _hex(f[1]), int(f[3]))
	for f in _table.get("copy", []):
		_copy(out, _hex(f[2]), pool, _hex(f[1]), int(f[3]))
	# The abilities, each clamped to the race's limits (START.EXE's table: STR min and max by sex, the percentile
	# maximum by sex, then INT-CHA min and max), into the permanent and current bytes.
	var rules := CreationRules.new()
	var have_limits := rules.load_ds(game_path) and GameData.ds_offset("creation", "limits") >= 0
	var lim := GameData.ds_offset("creation", "limits")
	var race := pool[0x2E]
	var sex := pool[0x9E] & 1
	var ab: Dictionary = _table.get("abilities", {})
	var from := _hex(ab.get("from", "0x10"))
	var to := _hex(ab.get("to", "0x10"))
	var stride := int(ab.get("stride", 2))
	var ex: Dictionary = _table.get("exceptional", {})
	var own := own_strength(spc)
	for i in 6:
		var v := pool[from + i]
		if i == 0 and own.x > 0:
			v = own.x
		if have_limits:
			var lo := rules.ds_byte(lim + race * 16 + sex) if i == 0 else rules.ds_byte(lim + race * 16 + 6 + (i - 1) * 2)
			var hi := rules.ds_byte(lim + race * 16 + 2 + sex) if i == 0 else rules.ds_byte(lim + race * 16 + 7 + (i - 1) * 2)
			v = clampi(v, lo, hi)
		out[to + i * stride] = v
		out[to + i * stride + 1] = v
	# The exceptional Strength as it is (a dwarf's 100 kept: seen), and the permanent Strength raised to the race's and
	# sex's percentile maximum where that is higher (the original's slip: docs/original-bugs.md C2).
	if not ex.is_empty():
		for t in ex.get("to", []):
			out[_hex(t)] = own.y if own.x > 0 else pool[_hex(ex.from)]
	if have_limits:
		var pct := rules.ds_byte(lim + race * 16 + 4 + sex)
		if pct > out[to]:
			out[to] = pct
	# Coins: all replaced (Curse: 300 platinum).
	var coins: Dictionary = _table.get("coins", {})
	if not coins.is_empty():
		var at := _hex(coins.at)
		for k in int(coins.get("count", 7)):
			out.encode_u16(at + 2 * k, int(coins.get("set", {}).get(str(k), 0)))
	if _table.has("party_place"):
		out[_hex(_table.party_place)] = place & 255
	return out


## The member's own Strength (STR, exceptional) under a raised one, from Pool's effects `spc`: the Strength effect in
## force (Enlarge 0x0C or Strength 0x26, power byte's bit 7 clear) holds the score to go back to (strength.gd); (0, 0)
## when none is in force, or with ORIGINAL'S BUGS on. The original's import takes Pool's current bytes, so a member
## wearing Gauntlets of Ogre Power, or under Enlarge or Strength when removed, comes in with that Strength for good
## (Curse's import keeps no items and only the racial effects; docs/original-bugs.md C13; DOSBox, Player 89's import:
## DURGIN 18/100 over a score of 14 (0x26, power 0x72), TOMAS 18/100 over 15 (0x73)).
static func own_strength(spc: PackedByteArray) -> Vector2i:
	if OriginalBugs.on():
		return Vector2i.ZERO
	for k in range(0, spc.size() - 8, 9):
		if spc[k] in Strength.TYPES and spc[k + 3] & 0x80 == 0:
			return Strength.unpack(spc[k + 3])
	return Vector2i.ZERO


static func _copy(out: PackedByteArray, to: int, src: PackedByteArray, from: int, n: int) -> void:
	for i in n:
		if to + i < out.size() and from + i < src.size():
			out[to + i] = src[from + i]


## The effects the import keeps (Curse: the racial ones), from Pool's .SPC records (9 bytes each).
static func kept_effects(spc: PackedByteArray) -> PackedByteArray:
	_load()
	var keep: Array = _table.get("effects_kept", [])
	var out := PackedByteArray()
	for k in range(0, spc.size() - 8, 9):
		if float(spc[k]) in keep:     # JSON numbers are floats
			out.append_array(spc.slice(k, k + 9))
	return out


## A Pool character file (.CHA or a saved game's CHRDAT .SAV) as a member of the game, its game record kept
## (PartyMember.GAME_RECORD_META); null when it can't be read. As the original's LoadChar (main chat 183; Talonius'
## Curse saveload.pas, read only): the files beside it are looked up by the character's name made a file name
## (file_stem), not by the file's own: the game's items and effects files (<NAME>.SWG, <NAME>.FX) if there are any,
## then Pool's effects (<NAME>.SPC) of which only the kept ones; so a saved game's member gets no racial effects
## unless a <NAME>.SPC is there too.
## `spc` false: Hillsfar's merge (path b) reads no .SPC (LoadChar takes it only in POOL's import).
static func member(pool_path: String, place: int, game_path: String, spc := true) -> PartyMember:
	var pool := GameData.read_bytes(pool_path)
	var folder := pool_path.get_base_dir()
	var name := ""
	if pool.size() > 0:
		for i in mini(pool[0], mini(15, pool.size() - 1)):
			name += char(pool[1 + i])
	var stem := folder.path_join(file_stem(name))
	var spc_data := GameData.read_bytes(stem + ".SPC")
	var rec := convert_record(pool, place, game_path, spc_data)
	if rec.is_empty():
		return null
	var d := RecordMap.to_engine(rec)
	var m := PartyMember.from_bytes(d, GameData.read_bytes(stem + "." + RecordMap.items_extension()))
	if m == null:
		return null
	m.set_meta(PartyMember.GAME_RECORD_META, rec)
	m.npc = d[0x84]     # as PartyMember.load_files
	# Only the effects the files hold (from_bytes gives every record its race's): a saved game's member with no
	# <NAME>.SPC joins with none (main chat 183, check 685: DORN, a dwarf from CHRDATJ7.SAV, saved with no .FX).
	m.affects = []
	SpecialAffects.add_records(m, GameData.read_bytes(stem + "." + RecordMap.effects_extension()))
	if spc:
		SpecialAffects.add_records(m, kept_effects(spc_data))
	m.raise_highest()
	load_time(m, game_path)
	m.refresh_load_word()     # LoadChar's RecalcStats: the load, the movement (12 with no items), THAC0 and AC
	return m


## What the game works out again as the member loads (import.json "load_time"): a thief's skills from the game's
## tables, the poison save's Constitution changes.
static func load_time(m: PartyMember, game_path: String) -> void:
	_load()
	var lt: Dictionary = _table.get("load_time", {})
	if lt.is_empty() or m.raw.size() < 0x7F:
		return
	if m.level_in(6) > 0:
		var t := ClassTables.load_from(game_path)
		if not t.thief.is_empty() and m.race_id >= 1 and m.race_id <= t.thief_race.size():
			var stale := int(lt.get("thief_stale", 0))
			var base_row: Array = t.thief[clampi(m.level_in(6), 1, t.thief.size()) - 1]
			var race_row: Array = t.thief_race[m.race_id - 1]
			for k in 8:
				var base: int = base_row[k]
				var adj: int = race_row[k]
				var v := 0
				if adj >= 0 or base >= -adj + stale:
					v = base + adj + stale
					if k < 5 and not t.thief_dex.is_empty():
						v += int(t.thief_dex[clampi(m.stats[3], 9, 18) - 9][k])
				m.raw[0x77 + k] = v & 255
	if m.saves.size() == 5:
		var con: int = m.stats[4]
		var change := 0
		if float(m.race_id) in lt.get("con_save_races", []):     # JSON numbers are floats
			# Original-bugs C4: the original adds the change (a worse save); fixed, it is the bonus Pool gives at the
			# roll, subtracted here (Curse's roll adds nothing for poison: SpecialAffects.poison_con_effect).
			var v := _range_value(lt.get("con_save_change", []), con)
			change += v if OriginalBugs.on() else -v
		change += _range_value(lt.get("con_save_high", []), con)
		if change != 0:
			m.saves[0] = maxi(m.saves[0] + change, 0)
			m.raw[0x6D] = m.saves[0] & 255


## import.json "load_time" (CurseTraining's saves take its Constitution changes too).
static func load_time_rules() -> Dictionary:
	_load()
	return _table.get("load_time", {})


static func range_value(ranges: Array, v: int) -> int:
	return _range_value(ranges, v)


static func _range_value(ranges: Array, v: int) -> int:
	for r in ranges:
		if v >= int(r[0]) and v <= int(r[1]):
			return int(r[2])
	return 0



## A character's name as the game's file name (DaxIo's SanitizeFileName, as Talonius' Curse rebuild reads it): each of
## the ten characters " .*,?/\\:;|" taken out as one pass finds them (a second of two together stays), the first 8 kept,
## upper case.
static func file_stem(name: String) -> String:
	for del in [" ", ".", "*", ",", "?", "/", "\\", ":", ";", "|"]:
		var limit := name.length()
		var i := 0
		while i < limit:
			if i < name.length() and name[i] == del:
				name = name.substr(0, i) + name.substr(i + 1)
			i += 1
	return name.left(8).to_upper()
