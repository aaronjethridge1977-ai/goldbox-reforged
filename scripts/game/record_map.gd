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


## The extension of the game's record file in a saved game (Pool's SAV; Death Knights' GAM: Combat Chat 210).
static func record_extension() -> String:
	_load()
	return String(_table.get("record", "SAV"))


## The extension of the game's item file beside a record (Pool's ITM; Curse's SWG).
static func items_extension() -> String:
	_load()
	return String(_table.get("items", "ITM"))


## The game's item record size (Pool's and Curse's 63; Silver Blades' 67: GameItem.list_from).
static func item_size() -> int:
	_load()
	return int(_table.get("item_size", GameItem.SIZE))


## A field whose numbers differ (record.json "values": [what, engine offset, game offset, {game: engine}]; Silver Blades'
## races, main chat 252): `v` read from the game (to_engine) or written back (not to_engine).
static func _renumber(out: PackedByteArray, at: int, table: Dictionary, to_engine_side: bool) -> void:
	if at >= out.size():
		return
	for k in table:
		if to_engine_side and int(k) == out[at]:
			out[at] = int(table[k])
			return
		if not to_engine_side and int(table[k]) == out[at]:
			out[at] = int(k)
			return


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
		if f.size() > 4:
			# A packed list (Combat Chat 91: Curse's 84 memorized-spell slots, sorted by id with the empty ones first
			# and a cast spell's slot left 0 in place: Talonius' Curse camp.pas SortMemorizedSpells, charhlp.pas, read
			# only): its non-zero bytes in order into the engine's n (the first n of them).
			var k := 0
			for i in int(f[4]):
				if k < n and g + i < d.size() and d[g + i] != 0 and e + k < ENGINE_SIZE:
					out[e + k] = d[g + i]
					k += 1
			continue
		for i in n:
			if g + i < d.size() and e + i < ENGINE_SIZE:
				out[e + i] = d[g + i]
	for v in _table.get("values", []):
		_renumber(out, String(v[1]).hex_to_int(), v[3], true)
	# An engine byte the game's record doesn't hold (record.json "constants": [what, engine offset, value]; Pools has no
	# "use strength" byte and counts Strength for everyone: Talonius' Pools charhlp.pas StrToHitAdjust, read only; main
	# chat 311, Combat 240's sheet: ours had THAC0 4 and 1D8+4 where the original has 1 and 1D8+10).
	for c in _table.get("constants", []):
		var at := String(c[1]).hex_to_int()
		if at < ENGINE_SIZE:
			out[at] = int(c[2])
	return out


## The engine's record moved back into the game's (main chat 182): the game's own record as it was loaded (raw: its
## fields ours doesn't model kept as they were; empty: zeros) with the table's fields written over it from the engine's
## offsets. Pool's (no table) comes back as it is.
static func from_engine(d: PackedByteArray, raw: PackedByteArray, packed: Array = []) -> PackedByteArray:
	_load()
	if _table.is_empty():
		return d
	var out := raw.duplicate()
	out.resize(game_size())
	for f in _table.get("fields", []):
		var e := String(f[1]).hex_to_int()
		var g := String(f[2]).hex_to_int()
		var n := int(f[3])
		if f.size() > 4:
			if not packed.is_empty() or n < int(f[4]) and _count(raw, g, int(f[4])) > n:
				# The member's whole list (Combat Chat 92: Curse keeps 84; the engine's record holds 21).
				_place(out, g, int(f[4]), packed.duplicate(), int(f[4]))
			else:
				_unpack(out, g, int(f[4]), d, e, n)
			continue
		for i in n:
			if e + i < d.size() and g + i < out.size():
				out[g + i] = d[e + i]
	for v in _table.get("values", []):
		var g := String(v[2]).hex_to_int()
		var e := String(v[1]).hex_to_int()
		# Two of the game's numbers on one of the engine's (Champions' two elves and two dwarves, main chat 269): the
		# record's own byte stays when it still maps to the engine's number.
		if g < raw.size() and e < d.size() and int(v[3].get(str(raw[g]), -1)) == d[e]:
			out[g] = raw[g]
			continue
		_renumber(out, g, v[3], false)
	return out


## A packed list back into the game's slots (to_engine's packed field): of the first n non-zero slots as loaded, each
## still in the engine's list keeps its place and a spell's copies gone go to 0 from its first slots (a cast spell's slot, as the original leaves it);
## slots past those n stay as they were; the engine's bytes not matched go into the first empty slots, then the whole
## list is sorted by id with the empty slots first (as the original's memorizing does).
static func _unpack(out: PackedByteArray, g: int, glen: int, d: PackedByteArray, e: int, n: int) -> void:
	var left := []
	for i in n:
		if e + i < d.size() and d[e + i] != 0:
			left.append(d[e + i])
	_place(out, g, glen, left, n)


## The non-zero bytes among a record's slots g .. g + glen.
static func _count(d: PackedByteArray, g: int, glen: int) -> int:
	var c := 0
	for i in glen:
		if g + i < d.size() and d[g + i] != 0:
			c += 1
	return c


## The packed list's game slots as [game offset, slot count] ([] when the game has none: Pool).
static func packed_field() -> Array:
	_load()
	for f in _table.get("fields", []):
		if f.size() > 4:
			return [String(f[2]).hex_to_int(), int(f[4])]
	return []


## A game record's packed list: its non-zero slot bytes in slot order (Combat Chat 92: all of Curse's 84 memorized
## spells, where the engine's record keeps 21: NESSA's 26 at Dexam's door lost SLOW's third, CONFUSION, FEEBLEMIND and
## HOLD MONSTERS).
static func packed_bytes(raw: PackedByteArray) -> Array:
	var out := []
	var pf := packed_field()
	if pf.is_empty():
		return out
	for i in int(pf[1]):
		if pf[0] + i < raw.size() and raw[pf[0] + i] != 0:
			out.append(raw[pf[0] + i])
	return out


## `left` (the bytes the member still has) into the game's slots: of the first n non-zero slots as loaded, each still
## in `left` keeps its place and the others go to 0; then the rest of `left` into the empty slots, all sorted.
static func _place(out: PackedByteArray, g: int, glen: int, left: Array, n: int) -> void:
	# A spell's copies gone since the load leave from its first slots (main chat 186, Combat Chat 93's h5 save H: the
	# original's cast empties the first slot holding the spell, Talonius' Curse charhlp.pas RemoveSpell, read only;
	# ALWYN's [4, 23, 23] became [4, 0, 23] there, ours had emptied the last).
	var slots_seen := []
	for i in glen:
		if g + i >= out.size() or slots_seen.size() >= n:
			break
		if out[g + i] != 0:
			slots_seen.append(i)
	var drop := {}
	for i in slots_seen:
		var b := out[g + i]
		drop[b] = int(drop.get(b, 0)) + 1
	for b in drop:
		drop[b] = maxi(0, int(drop[b]) - left.count(b))
	for i in slots_seen:
		var b := out[g + i]
		if int(drop[b]) > 0:
			drop[b] = int(drop[b]) - 1
			out[g + i] = 0
		else:
			left.remove_at(left.find(b))
	if left.is_empty():
		return
	for i in glen:
		if left.is_empty() or g + i >= out.size():
			break
		if out[g + i] == 0:
			out[g + i] = left.pop_front()
	var slots := []
	for i in glen:
		if g + i < out.size():
			slots.append(out[g + i])
	slots.sort_custom(func(a, b): return (a & 0x7F) < (b & 0x7F))
	for i in slots.size():
		out[g + i] = slots[i]
